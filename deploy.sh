#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "${YELLOW}Building AEO-Rank application...${NC}"
npm run build

if [ $? -eq 0 ]; then
    echo "${GREEN}✅ Build completed successfully${NC}"
    
    # Check if .htaccess exists
    if [ ! -f .htaccess ]; then
        echo "${RED}❌ .htaccess file not found!${NC}"
        exit 1
    fi
    
    echo "${YELLOW}Copying .htaccess to dist folder...${NC}"
    cp .htaccess dist/ || cp public/_redirects dist/
    
    echo "${GREEN}✅ Deployment files ready in dist/ folder${NC}"
    echo ""
    echo "${YELLOW}Next steps:${NC}"
    echo "1. Copy files to EC2: scp -r dist/* ubuntu@YOUR_EC2_IP:/var/www/html/"
    echo "2. SSH to EC2: ssh ubuntu@YOUR_EC2_IP"
    echo "3. Ensure .htaccess is in /var/www/html/"
    echo "4. Restart Apache: sudo systemctl restart apache2"
    echo ""
    echo "For detailed instructions, see EC2_DEPLOYMENT.md"
else
    echo "${RED}❌ Build failed!${NC}"
    exit 1
fi

