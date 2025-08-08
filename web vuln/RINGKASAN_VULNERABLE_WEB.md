# Ringkasan Vulnerable Web Application

## Overview
Script ini menginstalasi vulnerable web application untuk testing program incident response SOC berdasarkan kriteria yang diminta.

## Kriteria yang Dipenuhi

### ✅ 1. Server Apache 2.4.52 dengan CMS WordPress
- Apache web server versi 2.4.52
- WordPress CMS terinstalasi dan dikonfigurasi
- Port 8000/tcp terbuka dan aktif

### ✅ 2. File Sensitive
- Halaman login: `/wp-login.php`
- Informasi versi WordPress
- Username login: `wordpress-victim`
- Directory dan file sensitive lainnya

### ✅ 3. Kerentanan Contact Form 7
- **Unrestricted File Upload**: File dapat diupload tanpa validasi
- **Authenticated (Editor+) Arbitrary File Upload**: Upload file dengan role editor
- **Reflected Cross-Site Scripting (XSS)**: Input tidak disanitasi

### ✅ 4. Username Target
- Username: `wordpress-victim`
- Role: Administrator
- Password: `admin123`

## Script yang Dibuat

### 1. `install_vulnerable_web.sh`
**Fungsi**: Script utama untuk instalasi vulnerable web application

**Fitur**:
- ✅ Instalasi Apache 2.4.52 dengan konfigurasi port 8000
- ✅ Instalasi MySQL dan konfigurasi database
- ✅ Download dan setup WordPress CMS
- ✅ Instalasi Contact Form 7 versi vulnerable (5.3.2)
- ✅ Pembuatan kerentanan file upload
- ✅ Pembuatan kerentanan XSS via custom plugin
- ✅ Pembuatan user `wordpress-victim`
- ✅ Pembuatan file sensitive (credentials, backup, info)
- ✅ Konfigurasi firewall
- ✅ Testing instalasi
- ✅ Comprehensive logging

**Cara Penggunaan**:
```bash
chmod +x install_vulnerable_web.sh
sudo ./install_vulnerable_web.sh
```

### 2. `test_vulnerabilities.sh`
**Fungsi**: Script untuk testing kerentanan yang telah diinstalasi

**Fitur**:
- ✅ Test website availability
- ✅ Test login page accessibility
- ✅ Test file upload vulnerability
- ✅ Test XSS vulnerability (GET parameter & shortcode)
- ✅ Test Contact Form 7 vulnerabilities
- ✅ Test sensitive files access
- ✅ Test directory listing
- ✅ Test SQL injection
- ✅ Test WordPress version disclosure
- ✅ Test username enumeration
- ✅ Test file inclusion (LFI)
- ✅ Test command injection
- ✅ Generate comprehensive report

**Cara Penggunaan**:
```bash
chmod +x test_vulnerabilities.sh
./test_vulnerabilities.sh
```

### 3. `cleanup_vulnerable_web.sh`
**Fungsi**: Script untuk cleanup dan uninstall vulnerable web application

**Fitur**:
- ✅ Backup sebelum cleanup
- ✅ Stop services (Apache, MySQL)
- ✅ Hapus WordPress files
- ✅ Hapus database dan user
- ✅ Restore Apache configuration
- ✅ Hapus log files
- ✅ Hapus temporary files
- ✅ Restart services
- ✅ Verifikasi cleanup
- ✅ Manual cleanup instructions

**Cara Penggunaan**:
```bash
chmod +x cleanup_vulnerable_web.sh
sudo ./cleanup_vulnerable_web.sh
```

### 4. `setup_permissions.sh`
**Fungsi**: Script untuk memberikan permission execute pada semua script

**Cara Penggunaan**:
```bash
chmod +x setup_permissions.sh
./setup_permissions.sh
```

### 5. `README_VULNERABLE_WEB.md`
**Fungsi**: Dokumentasi lengkap penggunaan script

**Isi**:
- ✅ Kriteria web application
- ✅ Instruksi instalasi
- ✅ Konfigurasi default
- ✅ Fitur yang diinstalasi
- ✅ URL dan akses
- ✅ Kerentanan yang diimplementasi
- ✅ Testing kerentanan
- ✅ Logging
- ✅ Keamanan
- ✅ Troubleshooting
- ✅ Cleanup
- ✅ Integrasi dengan SOC Incident Response

## Konfigurasi Default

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

## URL dan Akses

### Website URLs
- **Website**: http://localhost:8000
- **Login**: http://localhost:8000/wp-login.php
- **Admin**: http://localhost:8000/wp-admin/

### Credentials
- **Username**: wordpress-victim
- **Password**: admin123
- **Email**: admin@vulnerable-site.local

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
function vulnerable_admin_xSS() {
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

## Logging System

### Log Files
- **Install Log**: `/var/log/vulnerable-web-install/install.log`
- **Error Log**: `/var/log/vulnerable-web-install/error.log`
- **Test Log**: `/tmp/vulnerability_test.log`
- **Cleanup Log**: `/tmp/cleanup_vulnerable_web.log`
- **Report**: `/tmp/vulnerability_report.txt`

### Monitoring
```bash
# Monitor install log
tail -f /var/log/vulnerable-web-install/install.log

# Monitor test log
tail -f /tmp/vulnerability_test.log

# Monitor Apache logs
tail -f /var/log/apache2/vulnerable-site_*.log
```

## Workflow Lengkap

### 1. Setup Permissions
```bash
./setup_permissions.sh
```

### 2. Install Vulnerable Web
```bash
sudo ./install_vulnerable_web.sh
```

### 3. Test Vulnerabilities
```bash
./test_vulnerabilities.sh
```

### 4. Review Results
```bash
cat /tmp/vulnerability_report.txt
```

### 5. Cleanup (Setelah Testing)
```bash
sudo ./cleanup_vulnerable_web.sh
```

## Integrasi dengan SOC Incident Response

Website ini dapat digunakan untuk testing program incident response dengan:

### Testing Scenarios
1. **File Defacement**: Modifikasi file index.php
2. **File Upload Attack**: Upload shell via Contact Form 7
3. **XSS Attack**: Via vulnerable plugin shortcode
4. **SQL Injection**: Via login form
5. **Directory Traversal**: Akses file sensitive

### Incident Response Phases
1. **Detection**: Deteksi defacement dan file upload
2. **Containment**: Block IP attacker
3. **Eradication**: Remove malicious files
4. **Recovery**: Restore website dari backup
5. **Post-Incident**: Document incident di MISP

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
1. **Apache tidak berjalan di port 8000**
   ```bash
   systemctl status apache2
   netstat -tlnp | grep :8000
   systemctl restart apache2
   ```

2. **WordPress tidak bisa diakses**
   ```bash
   ls -la /var/www/html/wordpress
   chown -R www-data:www-data /var/www/html/wordpress
   chmod -R 755 /var/www/html/wordpress
   ```

3. **Database connection error**
   ```bash
   systemctl status mysql
   mysql -u wp_user -p -e "USE wordpress_vuln; SHOW TABLES;"
   ```

4. **File upload tidak berfungsi**
   ```bash
   ls -la /var/www/html/wordpress/wp-content/uploads
   chmod -R 777 /var/www/html/wordpress/wp-content/uploads
   ```

## Backup dan Recovery

### Backup Location
- **Automatic Backup**: `/tmp/vulnerable_web_backup_YYYYMMDD_HHMMSS/`
- **Manual Backup**: Sesuai konfigurasi user

### Recovery Process
1. Restore WordPress files dari backup
2. Restore database dari backup
3. Restore Apache configuration
4. Restart services

## Performance Considerations

### System Requirements
- **Minimum**: 2GB RAM, 10GB disk space
- **Recommended**: 4GB RAM, 20GB disk space
- **OS**: Ubuntu 18.04+ / Debian 9+

### Optimization
- Apache worker processes disesuaikan dengan RAM
- MySQL buffer pool size disesuaikan
- PHP memory limit: 256M
- Upload max filesize: 100M

## Maintenance

### Regular Tasks
1. **Log Rotation**: Apache dan application logs
2. **Database Backup**: Regular backup database
3. **Security Updates**: Update dependencies
4. **Cleanup**: Hapus temporary files

### Monitoring
1. **Service Status**: Apache, MySQL
2. **Disk Space**: Monitor disk usage
3. **Memory Usage**: Monitor RAM usage
4. **Network**: Monitor port accessibility

## Conclusion

Script ini telah berhasil mengimplementasi semua kriteria yang diminta:

✅ **Apache 2.4.52** dengan WordPress CMS  
✅ **Port 8000/tcp** terbuka  
✅ **File sensitive** tersedia  
✅ **Contact Form 7** dengan kerentanan  
✅ **Username wordpress-victim** terdeteksi  
✅ **Comprehensive logging** dan testing  
✅ **Cleanup script** untuk uninstall  

Website ini siap digunakan untuk testing program incident response SOC dengan berbagai skenario serangan yang dapat dideteksi dan ditangani oleh sistem incident response yang telah dikembangkan.
