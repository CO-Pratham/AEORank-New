# Deploying AEO-Rank to Amazon EC2

This guide will help you deploy your React SPA to Amazon EC2 and fix 404 errors on routes.

## Prerequisites
- EC2 instance running (Ubuntu/Debian recommended)
- SSH access to your EC2 instance
- Domain name (optional but recommended)

## Method 1: Using Apache

### Step 1: Install Apache
```bash
sudo apt update
sudo apt install apache2 -y
```

### Step 2: Copy your built files to EC2
From your local machine:
```bash
# Build your app
npm run build

# Copy dist folder to EC2
scp -r dist/* ubuntu@your-ec2-ip:/var/www/html/
```

### Step 3: Copy .htaccess file
```bash
scp .htaccess ubuntu@your-ec2-ip:/var/www/html/
```

### Step 4: Enable mod_rewrite
```bash
ssh ubuntu@your-ec2-ip
sudo a2enmod rewrite
sudo service apache2 restart
```

### Step 5: Configure Apache (if issues persist)
```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

Add this inside the `<VirtualHost *:80>` block:
```apache
<Directory /var/www/html>
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
```

Restart Apache:
```bash
sudo systemctl restart apache2
```

## Method 2: Using Nginx (Recommended)

### Step 1: Install Nginx
```bash
sudo apt update
sudo apt install nginx -y
```

### Step 2: Copy built files
```bash
scp -r dist/* ubuntu@your-ec2-ip:/var/www/aeorank/dist/
```

### Step 3: Update nginx configuration
```bash
ssh ubuntu@your-ec2-ip
sudo nano /etc/nginx/sites-available/default
```

Replace the content with:
```nginx
server {
    listen 80;
    server_name your-domain.com;  # Replace with your domain or remove this line for default
    
    root /var/www/aeorank/dist;
    index index.html;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/javascript application/json;

    # Static assets caching
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        access_log off;
    }

    # SPA routing - serve index.html for all routes
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Error pages
    error_page 404 /index.html;
}
```

### Step 4: Test and restart Nginx
```bash
sudo nginx -t
sudo systemctl restart nginx
```

## Method 3: Using Node.js with Serve

### Step 1: Install Node.js and npm
```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

### Step 2: Install serve globally
```bash
sudo npm install -g serve
```

### Step 3: Copy files and run
```bash
# On your local machine
npm run build
scp -r dist ubuntu@your-ec2-ip:/var/www/aeorank/

# On EC2
ssh ubuntu@your-ec2-ip
cd /var/www/aeorank/dist
sudo serve -s . -l 80
```

### Step 4: Setup PM2 for process management
```bash
sudo npm install -g pm2
pm2 start serve --name "aeorank" -- -s /var/www/aeorank/dist -l 80
pm2 startup
pm2 save
```

## Troubleshooting

### 404 Errors on Routes
If you're still getting 404 errors, make sure:
1. The `_redirects` file is in your `public/` folder (already there)
2. `.htaccess` file is in your `dist/` folder after build
3. Server rewrite module is enabled (for Apache)
4. Nginx config has the `try_files` directive

### Check if files are deployed
```bash
ls -la /var/www/html/  # For Apache
ls -la /var/www/aeorank/dist/  # For Nginx
```

### Check server logs
```bash
# Apache
sudo tail -f /var/log/apache2/error.log

# Nginx
sudo tail -f /var/log/nginx/error.log
```

### Firewall Configuration
```bash
# Allow HTTP traffic
sudo ufw allow 'Nginx Full'
# or
sudo ufw allow 'Apache Full'

# Check status
sudo ufw status
```

## SSL/HTTPS Setup (Optional but Recommended)

### Using Certbot (Let's Encrypt)
```bash
sudo apt install certbot python3-certbot-apache  # For Apache
# or
sudo apt install certbot python3-certbot-nginx   # For Nginx

# Get certificate (replace with your domain)
sudo certbot --nginx  # or --apache

# Auto-renewal
sudo certbot renew --dry-run
```

## Quick Deploy Script

Create a `deploy.sh` file:
```bash
#!/bin/bash
echo "Building application..."
npm run build

echo "Deploying to EC2..."
scp -r dist/* ubuntu@YOUR_EC2_IP:/var/www/html/

echo "Deploying .htaccess..."
scp .htaccess ubuntu@YOUR_EC2_IP:/var/www/html/

echo "Done!"
```

Make it executable:
```bash
chmod +x deploy.sh
./deploy.sh
```

