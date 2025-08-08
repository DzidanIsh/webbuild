# Vulnerable Web Application Installation

Script ini menginstalasi vulnerable web application untuk testing program incident response SOC.

## Kriteria Web Application

### 1. Server Apache 2.4.52 dengan CMS WordPress
- Apache web server versi 2.4.52
- WordPress CMS terinstalasi dan dikonfigurasi
- Port 8000/tcp terbuka dan aktif

### 2. File Sensitive
- Halaman login: `/wp-login.php`
- Informasi versi WordPress
- Username login: `wordpress-victim`
- Directory dan file sensitive lainnya

### 3. Kerentanan Contact Form 7
- **Unrestricted File Upload**: File dapat diupload tanpa validasi
- **Authenticated (Editor+) Arbitrary File Upload**: Upload file dengan role editor
- **Reflected Cross-Site Scripting (XSS)**: Input tidak disanitasi

### 4. Username Target
- Username: `wordpress-victim`
- Role: Administrator
- Password: `admin123`

## Instalasi

### Prerequisites
- Ubuntu/Debian system
- Root privileges
- Internet connection

### Cara Menjalankan

```bash
# Berikan permission execute
chmod +x install_vulnerable_web.sh

# Jalankan sebagai root
sudo ./install_vulnerable_web.sh
```

### Konfigurasi Default

```bash
# Web Server
WEB_DIR="/var/www/html"
WP_DIR="/var/www/html/wordpress"
APACHE_PORT="8000"

# Database
WP_DB_NAME="wordpress_vuln"
WP_DB_USER="wp_user"
WP_DB_PASS="wp_pass123"

# Admin User
WP_ADMIN_USER="wordpress-victim"
WP_ADMIN_PASS="admin123"
WP_ADMIN_EMAIL="admin@vulnerable-site.local"
```

## Fitur yang Diinstalasi

### 1. Apache Web Server
- Versi: 2.4.52
- Port: 8000/tcp
- Virtual host: `vulnerable-site.local`
- Mod_rewrite dan mod_cgi enabled

### 2. MySQL Database
- Database: `wordpress_vuln`
- User: `wp_user`
- Password: `wp_pass123`

### 3. WordPress CMS
- Versi terbaru dari wordpress.org
- WP-CLI untuk manajemen
- Debug mode enabled
- Upload directory dengan permissions 777

### 4. Contact Form 7 Plugin
- Versi vulnerable (5.3.2)
- Unrestricted file upload
- Authenticated arbitrary file upload
- Reflected XSS vulnerabilities

### 5. Custom Vulnerable Plugin
- Plugin dengan kerentanan XSS
- Shortcode: `[vulnerable_xss]`
- Admin panel XSS vulnerability

### 6. File Sensitive
- `sensitive-info.txt`: Informasi sistem dan credentials
- `database-backup.sql`: Backup database
- `wp-config-backup.php`: Backup konfigurasi
- `test-upload.php`: File untuk testing upload

## URL dan Akses

### Website URLs
- **Website**: http://localhost:8000
- **Login**: http://localhost:8000/wp-login.php
- **Admin**: http://localhost:8000/wp-admin/

### Credentials
- **Username**: wordpress-victim
- **Password**: admin123
- **Email**: admin@vulnerable-site.local

### Directories
- **WordPress**: `/var/www/html/wordpress`
- **Uploads**: `/var/www/html/wordpress/wp-content/uploads`
- **Plugins**: `/var/www/html/wordpress/wp-content/plugins`

## Kerentanan yang Diimplementasi

### 1. File Upload Vulnerabilities
```bash
# Upload directory dengan permissions 777
chmod -R 777 /var/www/html/wordpress/wp-content/uploads

# .htaccess untuk eksekusi file
Options +ExecCGI
AddHandler cgi-script .php .pl .py .jsp .asp .sh .cgi
```

### 2. XSS Vulnerabilities
```php
// Vulnerable shortcode
function vulnerable_xss_shortcode($atts) {
    $user_input = isset($_GET['xss_param']) ? $_GET['xss_param'] : '';
    return '<div>' . $user_input . '</div>'; // No sanitization
}

// Admin panel XSS
function vulnerable_admin_xss() {
    if(isset($_POST['vulnerable_field'])) {
        $user_input = $_POST['vulnerable_field'];
        echo '<script>alert("' . $user_input . '");</script>';
    }
}
```

### 3. Contact Form 7 Vulnerabilities
- Unrestricted file upload tanpa validasi
- Authenticated arbitrary file upload untuk editor+
- Reflected XSS di form processing

## Testing Kerentanan

### 1. File Upload Test
```bash
# Upload file PHP
curl -X POST -F "file=@shell.php" http://localhost:8000/wp-content/uploads/test-upload.php
```

### 2. XSS Test
```bash
# Test XSS via shortcode
curl "http://localhost:8000/?xss_param=<script>alert('XSS')</script>"

# Test XSS via shortcode
curl "http://localhost:8000/?p=1&xss_param=<script>alert('XSS')</script>"
```

### 3. Contact Form 7 Test
```bash
# Test file upload via Contact Form 7
# Akses form di: http://localhost:8000/wp-admin/admin.php?page=wpcf7
```

## Logging

### Log Files
- **Install Log**: `/var/log/vulnerable-web-install/install.log`
- **Error Log**: `/var/log/vulnerable-web-install/error.log`
- **Apache Access**: `/var/log/apache2/vulnerable-site_access.log`
- **Apache Error**: `/var/log/apache2/vulnerable-site_error.log`

### Monitoring
```bash
# Monitor install log
tail -f /var/log/vulnerable-web-install/install.log

# Monitor Apache logs
tail -f /var/log/apache2/vulnerable-site_*.log
```

## Keamanan

### ⚠️ PERINGATAN KEAMANAN
- Website ini **HANYA** untuk testing keamanan
- **JANGAN** gunakan di lingkungan produksi
- **JANGAN** expose ke internet publik
- **HAPUS** setelah selesai testing

### Firewall Configuration
```bash
# Port yang dibuka
ufw allow 8000/tcp  # Apache
ufw allow 80/tcp    # HTTP
ufw allow 22/tcp    # SSH
```

## Troubleshooting

### Common Issues

#### 1. Apache tidak berjalan di port 8000
```bash
# Cek status Apache
systemctl status apache2

# Cek port yang digunakan
netstat -tlnp | grep :8000

# Restart Apache
systemctl restart apache2
```

#### 2. WordPress tidak bisa diakses
```bash
# Cek permissions
ls -la /var/www/html/wordpress

# Set permissions
chown -R www-data:www-data /var/www/html/wordpress
chmod -R 755 /var/www/html/wordpress
```

#### 3. Database connection error
```bash
# Cek MySQL status
systemctl status mysql

# Test database connection
mysql -u wp_user -p -e "USE wordpress_vuln; SHOW TABLES;"
```

#### 4. File upload tidak berfungsi
```bash
# Cek upload directory permissions
ls -la /var/www/html/wordpress/wp-content/uploads

# Set permissions
chmod -R 777 /var/www/html/wordpress/wp-content/uploads
```

## Cleanup

### Hapus Website
```bash
# Stop services
systemctl stop apache2
systemctl stop mysql

# Remove files
rm -rf /var/www/html/wordpress

# Remove database
mysql -u root -e "DROP DATABASE wordpress_vuln;"
mysql -u root -e "DROP USER 'wp_user'@'localhost';"

# Remove logs
rm -rf /var/log/vulnerable-web-install
```

### Reset Apache Configuration
```bash
# Restore default configuration
cp /etc/apache2/sites-available/000-default.conf.backup /etc/apache2/sites-available/000-default.conf
a2ensite 000-default
a2dissite vulnerable-site
systemctl restart apache2
```

## Integrasi dengan SOC Incident Response

Website ini dapat digunakan untuk testing program incident response dengan:

1. **Detection Phase**: Deteksi defacement dan file upload
2. **Containment Phase**: Block IP attacker
3. **Eradication Phase**: Remove malicious files
4. **Recovery Phase**: Restore website dari backup
5. **Post-Incident**: Document incident di MISP

### Testing Scenarios
- File defacement di halaman utama
- Upload shell/backdoor via Contact Form 7
- XSS attack via vulnerable plugin
- SQL injection via login form
- Directory traversal attacks
