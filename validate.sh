#!/bin/bash
# Deployment Validation Script for Cyber Competition Infrastructure

set -e

echo "======================================"
echo "Competition Infrastructure Validator"
echo "======================================"
echo ""

# Check if outputs exist
if [ ! -f "outputs/competitors.json" ]; then
    echo "❌ Error: outputs/competitors.json not found"
    echo "   Run 'terraform apply' first"
    exit 1
fi

echo "✓ Found competitor credentials file"
echo ""

# Parse JSON
TOTAL_COMPETITORS=$(jq '.competitors | length' outputs/competitors.json)
echo "📊 Total Competitors: $TOTAL_COMPETITORS"
echo ""

# Function to test connectivity
test_connectivity() {
    local ip=$1
    local port=$2
    local name=$3
    
    if timeout 2 bash -c "cat < /dev/null > /dev/tcp/$ip/$port" 2>/dev/null; then
        echo "  ✓ $name ($ip:$port) - Reachable"
        return 0
    else
        echo "  ✗ $name ($ip:$port) - Not reachable"
        return 1
    fi
}

# Test each competitor environment
echo "🔍 Testing Connectivity..."
echo ""

for i in $(seq 0 $((TOTAL_COMPETITORS-1))); do
    COMP_ID=$(jq -r ".competitors[$i].id" outputs/competitors.json)
    DC_IP=$(jq -r ".competitors[$i].dc_public_ip" outputs/competitors.json)
    WIN_IP=$(jq -r ".competitors[$i].win_client_public_ip" outputs/competitors.json)
    LIN_IP=$(jq -r ".competitors[$i].linux_client_public_ip" outputs/competitors.json)
    
    echo "Competitor $COMP_ID:"
    
    # Test RDP to DC
    test_connectivity "$DC_IP" 3389 "DC RDP"
    
    # Test RDP to Windows Client
    test_connectivity "$WIN_IP" 3389 "Win Client RDP"
    
    # Test SSH to Linux Client
    test_connectivity "$LIN_IP" 22 "Linux Client SSH"
    
    echo ""
done

# Summary
echo "======================================"
echo "📋 Summary"
echo "======================================"
echo ""
echo "Credentials Files:"
echo "  - outputs/competitors.md (Markdown)"
echo "  - outputs/competitors.json (JSON)"
echo "  - outputs/competitors.csv (CSV)"
echo ""
echo "Next Steps:"
echo "  1. Verify DC promotion (wait 10-15 min after apply)"
echo "  2. Test RDP to one DC"
echo "  3. Test domain join from Windows client"
echo "  4. Test domain join from Linux client"
echo "  5. Distribute credentials to competitors"
echo ""
echo "Quick Access Test:"
FIRST_DC=$(jq -r '.competitors[0].dc_public_ip' outputs/competitors.json)
FIRST_LIN=$(jq -r '.competitors[0].linux_client_public_ip' outputs/competitors.json)
echo "  RDP to first DC: $FIRST_DC (User: Administrator)"
echo "  SSH to first Linux: ssh ubuntu@$FIRST_LIN (Password: P@ssw0rd)"
echo ""
