#!/bin/bash

# =================================================================
# SETUP PERMISSIONS SCRIPT
# =================================================================
# Script untuk memberikan permission execute pada semua script
# =================================================================

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== SETUP PERMISSIONS ===${NC}"
echo -e "Memberikan permission execute pada script vulnerable web application"
echo ""

# List of scripts to make executable
scripts=(
    "install_vulnerable_web.sh"
    "test_vulnerabilities.sh"
    "cleanup_vulnerable_web.sh"
)

# Make scripts executable
for script in "${scripts[@]}"; do
    if [ -f "$script" ]; then
        chmod +x "$script"
        echo -e "${GREEN}✓${NC} $script - permission execute diberikan"
    else
        echo -e "${YELLOW}⚠${NC} $script - file tidak ditemukan"
    fi
done

echo ""
echo -e "${BLUE}=== USAGE INSTRUCTIONS ===${NC}"
echo -e "${GREEN}1. Install Vulnerable Web:${NC}"
echo -e "   sudo ./install_vulnerable_web.sh"
echo ""
echo -e "${GREEN}2. Test Vulnerabilities:${NC}"
echo -e "   ./test_vulnerabilities.sh"
echo ""
echo -e "${GREEN}3. Cleanup Web Application:${NC}"
echo -e "   sudo ./cleanup_vulnerable_web.sh"
echo ""
echo -e "${YELLOW}PERINGATAN:${NC} Website ini dibuat untuk testing keamanan!"
echo -e "${YELLOW}Jangan gunakan di lingkungan produksi!${NC}"
