#!/bin/bash

# =================================================================
# VULNERABLE WEB APPLICATION INSTALLATION SCRIPT
# =================================================================
# Kriteria:
# 1. Apache 2.4.52 dengan CMS WordPress
# 2. Port 8000/tcp terbuka
# 3. File sensitive: /wp-login.php, versi WordPress, username login
# 4. Kerentanan Contact Form 7: Unrestricted File Upload, 
#    Authenticated Arbitrary File Upload, Reflected XSS
# 5. Username: wordpress-victim
# =================================================================

# Konfigurasi
WEB_DIR="/var/www/html"
WP_DIR="$WEB_DIR/wordpress"
APACHE_PORT="8000"
MYSQL_ROOT_PASS="root123"
WP_DB_NAME="wordpress_vuln"
WP_DB_USER="wp_user"
WP_DB_PASS="wp_pass123"
WP_ADMIN_USER="wordpress-victim"
WP_ADMIN_PASS="admin123"
WP_ADMIN_EMAIL="admin@vulnerable-site.local"

# Log file
LOG_DIR="/var/log/vulnerable-web-install"
LOG_FILE="$LOG_DIR/install.log"
ERROR_LOG="$LOG_DIR/error.log"

# Colors untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fungsi logging
log_message() {
    local level=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

log_info() {
    log_message "INFO" "$1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
    log_message "SUCCESS" "$1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
    log_message "WARNING" "$1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    log_message "ERROR" "$1"
    echo "$1" >> "$ERROR_LOG"
}

log_debug() {
    log_message "DEBUG" "$1"
}

# Fungsi untuk menjalankan command dengan logging
run_command() {
    local cmd="$1"
    local description="$2"
    
    log_info "Menjalankan: $description"
    log_debug "Command: $cmd"
    
    if eval "$cmd" >> "$LOG_FILE" 2>&1; then
        log_success "$description berhasil"
        return 0
    else
        log_error "$description gagal"
        return 1
    fi
}

# Fungsi untuk mengecek apakah command berhasil
check_command() {
    if [ $? -eq 0 ]; then
        log_success "$1"
    else
        log_error "$1"
        exit 1
    fi
}

# Fungsi untuk mengecek apakah user adalah root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        log_error "Script ini harus dijalankan sebagai root"
        exit 1
    fi
}

# Fungsi untuk membuat direktori log
setup_logging() {
    log_info "Menyiapkan sistem logging"
    mkdir -p "$LOG_DIR"
    touch "$LOG_FILE" "$ERROR_LOG"
    chmod 644 "$LOG_FILE" "$ERROR_LOG"
    log_success "Sistem logging siap"
}

# Fungsi untuk update sistem
update_system() {
    log_info "Memperbarui sistem"
    run_command "apt update" "Update package list"
    run_command "apt upgrade -y" "Upgrade packages"
    check_command "Update sistem"
}

# Fungsi untuk instalasi dependencies
install_dependencies() {
    log_info "Menginstalasi dependencies"
    
    local packages=(
        "apache2"
        "mysql-server"
        "php"
        "php-mysql"
        "php-curl"
        "php-gd"
        "php-mbstring"
        "php-xml"
        "php-xmlrpc"
        "php-soap"
        "php-intl"
        "php-zip"
        "unzip"
        "wget"
        "curl"
        "git"
        "certbot"
        "python3-certbot-apache"
    )
    
    for package in "${packages[@]}"; do
        run_command "apt install -y $package" "Instalasi $package"
    done
    
    check_command "Instalasi dependencies"
}

# Fungsi untuk konfigurasi Apache
configure_apache() {
    log_info "Mengkonfigurasi Apache"
    
    # Backup konfigurasi default
    run_command "cp /etc/apache2/sites-available/000-default.conf /etc/apache2/sites-available/000-default.conf.backup" "Backup konfigurasi Apache default"
    
    # Buat konfigurasi untuk port 8000
    cat > /etc/apache2/sites-available/vulnerable-site.conf << EOF
<VirtualHost *:$APACHE_PORT>
    ServerName vulnerable-site.local
    ServerAdmin webmaster@vulnerable-site.local
    DocumentRoot $WP_DIR
    
    <Directory $WP_DIR>
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog \${APACHE_LOG_DIR}/vulnerable-site_error.log
    CustomLog \${APACHE_LOG_DIR}/vulnerable-site_access.log combined
    
    # Konfigurasi untuk kerentanan file upload
    <Directory $WP_DIR/wp-content/uploads>
        Options +ExecCGI
        AddHandler cgi-script .php .pl .py .jsp .asp .sh .cgi
        AllowOverride None
        Require all granted
    </Directory>
</VirtualHost>
EOF
    
    # Enable mod_rewrite dan mod_cgi
    run_command "a2enmod rewrite" "Enable mod_rewrite"
    run_command "a2enmod cgi" "Enable mod_cgi"
    
    # Konfigurasi port 8000
    echo "Listen $APACHE_PORT" > /etc/apache2/ports.conf
    echo "Listen 80" >> /etc/apache2/ports.conf
    
    # Enable site
    run_command "a2ensite vulnerable-site" "Enable vulnerable site"
    run_command "a2dissite 000-default" "Disable default site"
    
    # Restart Apache
    run_command "systemctl restart apache2" "Restart Apache"
    run_command "systemctl enable apache2" "Enable Apache service"
    
    check_command "Konfigurasi Apache"
}

# Fungsi untuk konfigurasi MySQL
configure_mysql() {
    log_info "Mengkonfigurasi MySQL"
    
    # Start dan enable MySQL
    run_command "systemctl start mysql" "Start MySQL service"
    run_command "systemctl enable mysql" "Enable MySQL service"
    
    # Buat database dan user untuk WordPress
    mysql -u root -e "CREATE DATABASE IF NOT EXISTS $WP_DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
    mysql -u root -e "CREATE USER IF NOT EXISTS '$WP_DB_USER'@'localhost' IDENTIFIED BY '$WP_DB_PASS';" 2>/dev/null
    mysql -u root -e "GRANT ALL PRIVILEGES ON $WP_DB_NAME.* TO '$WP_DB_USER'@'localhost';" 2>/dev/null
    mysql -u root -e "FLUSH PRIVILEGES;" 2>/dev/null
    
    check_command "Konfigurasi MySQL"
}

# Fungsi untuk download dan instalasi WordPress
install_wordpress() {
    log_info "Menginstalasi WordPress"
    
    # Buat direktori WordPress
    run_command "mkdir -p $WP_DIR" "Buat direktori WordPress"
    
    # Download WordPress
    run_command "wget https://wordpress.org/latest.tar.gz -O /tmp/wordpress.tar.gz" "Download WordPress"
    run_command "tar -xzf /tmp/wordpress.tar.gz -C /tmp" "Extract WordPress"
    run_command "cp -r /tmp/wordpress/* $WP_DIR/" "Copy WordPress files"
    
    # Set permissions
    run_command "chown -R www-data:www-data $WP_DIR" "Set ownership WordPress"
    run_command "chmod -R 755 $WP_DIR" "Set permissions WordPress"
    run_command "chmod -R 777 $WP_DIR/wp-content/uploads" "Set upload directory permissions"
    
    # Buat wp-config.php
    cat > $WP_DIR/wp-config.php << EOF
<?php
define('DB_NAME', '$WP_DB_NAME');
define('DB_USER', '$WP_DB_USER');
define('DB_PASSWORD', '$WP_DB_PASS');
define('DB_HOST', 'localhost');
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

define('AUTH_KEY',         'put your unique phrase here');
define('SECURE_AUTH_KEY',  'put your unique phrase here');
define('LOGGED_IN_KEY',    'put your unique phrase here');
define('NONCE_KEY',        'put your unique phrase here');
define('AUTH_SALT',        'put your unique phrase here');
define('SECURE_AUTH_SALT', 'put your unique phrase here');
define('LOGGED_IN_SALT',   'put your unique phrase here');
define('NONCE_SALT',       'put your unique phrase here');

\$table_prefix = 'wp_';

define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);

define('WP_MEMORY_LIMIT', '256M');
define('UPLOAD_MAX_FILESIZE', '100M');
define('POST_MAX_SIZE', '100M');

if ( !defined('ABSPATH') )
    define('ABSPATH', dirname(__FILE__) . '/');

require_once(ABSPATH . 'wp-settings.php');
EOF
    
    check_command "Instalasi WordPress"
}

# Fungsi untuk setup WordPress via WP-CLI
setup_wordpress() {
    log_info "Setup WordPress via WP-CLI"
    
    # Install WP-CLI
    run_command "curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar" "Download WP-CLI"
    run_command "chmod +x wp-cli.phar" "Set WP-CLI permissions"
    run_command "mv wp-cli.phar /usr/local/bin/wp" "Move WP-CLI to PATH"
    
    # Setup WordPress
    cd $WP_DIR
    run_command "wp core install --url=http://localhost:$APACHE_PORT --title='Vulnerable WordPress Site' --admin_user=$WP_ADMIN_USER --admin_password=$WP_ADMIN_PASS --admin_email=$WP_ADMIN_EMAIL --skip-email" "Setup WordPress core"
    
    check_command "Setup WordPress"
}

# Fungsi untuk instalasi dan konfigurasi Contact Form 7
install_contact_form7() {
    log_info "Menginstalasi Contact Form 7"
    
    cd $WP_DIR
    
    # Install Contact Form 7
    run_command "wp plugin install contact-form-7 --activate" "Instalasi Contact Form 7"
    
    # Install versi vulnerable (5.3.2)
    run_command "wp plugin deactivate contact-form-7" "Deactivate Contact Form 7"
    run_command "wp plugin delete contact-form-7" "Delete Contact Form 7"
    
    # Download versi vulnerable
    run_command "wget https://downloads.wordpress.org/plugin/contact-form-7.5.3.2.zip -O /tmp/contact-form-7-vuln.zip" "Download Contact Form 7 vulnerable version"
    run_command "wp plugin install /tmp/contact-form-7-vuln.zip --activate" "Install vulnerable Contact Form 7"
    
    check_command "Instalasi Contact Form 7"
}

# Fungsi untuk membuat kerentanan file upload
create_upload_vulnerability() {
    log_info "Membuat kerentanan file upload"
    
    # Buat file .htaccess untuk mengizinkan eksekusi file di uploads
    cat > $WP_DIR/wp-content/uploads/.htaccess << EOF
Options +ExecCGI
AddHandler cgi-script .php .pl .py .jsp .asp .sh .cgi
<FilesMatch "\.(php|pl|py|jsp|asp|sh|cgi)$">
    SetHandler cgi-script
</FilesMatch>
EOF
    
    # Buat file PHP sederhana untuk testing upload
    cat > $WP_DIR/wp-content/uploads/test-upload.php << 'EOF'
<?php
if(isset($_FILES['file'])) {
    $upload_dir = wp_upload_dir();
    $file = $_FILES['file'];
    $upload_path = $upload_dir['basedir'] . '/' . basename($file['name']);
    
    if(move_uploaded_file($file['tmp_name'], $upload_path)) {
        echo "File uploaded successfully to: " . $upload_path;
    } else {
        echo "Upload failed";
    }
}
?>
EOF
    
    # Set permissions untuk uploads
    run_command "chmod -R 777 $WP_DIR/wp-content/uploads" "Set upload permissions"
    
    check_command "Pembuatan kerentanan file upload"
}

# Fungsi untuk membuat kerentanan XSS
create_xss_vulnerability() {
    log_info "Membuat kerentanan XSS"
    
    # Buat custom plugin dengan kerentanan XSS
    mkdir -p $WP_DIR/wp-content/plugins/vulnerable-xss-plugin
    
    cat > $WP_DIR/wp-content/plugins/vulnerable-xss-plugin/vulnerable-xss-plugin.php << 'EOF'
<?php
/*
Plugin Name: Vulnerable XSS Plugin
Description: Plugin dengan kerentanan XSS untuk testing
Version: 1.0
Author: Security Tester
*/

// Kerentanan XSS - tidak ada sanitasi input
function vulnerable_xss_shortcode($atts) {
    $user_input = isset($_GET['xss_param']) ? $_GET['xss_param'] : '';
    return '<div>' . $user_input . '</div>'; // Vulnerable - no sanitization
}
add_shortcode('vulnerable_xss', 'vulnerable_xss_shortcode');

// Kerentanan XSS di admin panel
function vulnerable_admin_xss() {
    if(isset($_POST['vulnerable_field'])) {
        $user_input = $_POST['vulnerable_field'];
        echo '<script>alert("' . $user_input . '");</script>'; // Vulnerable
    }
}
add_action('admin_footer', 'vulnerable_admin_xss');
EOF
    
    # Aktifkan plugin
    cd $WP_DIR
    run_command "wp plugin activate vulnerable-xss-plugin" "Aktifkan vulnerable XSS plugin"
    
    check_command "Pembuatan kerentanan XSS"
}

# Fungsi untuk membuat user wordpress-victim
create_victim_user() {
    log_info "Membuat user wordpress-victim"
    
    cd $WP_DIR
    
    # Buat user dengan role administrator
    run_command "wp user create $WP_ADMIN_USER $WP_ADMIN_EMAIL --role=administrator --user_pass=$WP_ADMIN_PASS" "Buat user wordpress-victim"
    
    # Set user sebagai admin utama
    run_command "wp user set-role $WP_ADMIN_USER administrator" "Set role administrator"
    
    check_command "Pembuatan user wordpress-victim"
}

# Fungsi untuk membuat file sensitive
create_sensitive_files() {
    log_info "Membuat file sensitive"
    
    # Buat file dengan informasi sensitive
    cat > $WP_DIR/sensitive-info.txt << EOF
=== INFORMASI SENSITIVE ===
WordPress Version: $(wp core version --path=$WP_DIR)
Database Name: $WP_DB_NAME
Database User: $WP_DB_USER
Admin Username: $WP_ADMIN_USER
Admin Email: $WP_ADMIN_EMAIL
Upload Directory: $WP_DIR/wp-content/uploads
Apache Port: $APACHE_PORT
Server Info: Apache/2.4.52
PHP Version: $(php -v | head -n1)
MySQL Version: $(mysql --version)
========================
EOF
    
    # Buat file backup database
    run_command "mysqldump -u $WP_DB_USER -p$WP_DB_PASS $WP_DB_NAME > $WP_DIR/database-backup.sql" "Buat backup database"
    
    # Buat file dengan credentials
    cat > $WP_DIR/wp-config-backup.php << EOF
<?php
// Backup konfigurasi - HAPUS FILE INI SETELAH INSTALASI!
define('DB_NAME', '$WP_DB_NAME');
define('DB_USER', '$WP_DB_USER');
define('DB_PASSWORD', '$WP_DB_PASS');
define('DB_HOST', 'localhost');
EOF
    
    # Set permissions untuk file sensitive
    run_command "chmod 644 $WP_DIR/sensitive-info.txt" "Set permissions sensitive info"
    run_command "chmod 644 $WP_DIR/database-backup.sql" "Set permissions database backup"
    run_command "chmod 644 $WP_DIR/wp-config-backup.php" "Set permissions wp-config backup"
    
    check_command "Pembuatan file sensitive"
}

# Fungsi untuk konfigurasi firewall
configure_firewall() {
    log_info "Mengkonfigurasi firewall"
    
    # Allow port 8000
    run_command "ufw allow $APACHE_PORT/tcp" "Allow port $APACHE_PORT"
    run_command "ufw allow 80/tcp" "Allow port 80"
    run_command "ufw allow 22/tcp" "Allow SSH"
    
    check_command "Konfigurasi firewall"
}

# Fungsi untuk testing instalasi
test_installation() {
    log_info "Testing instalasi"
    
    # Test Apache
    if curl -s -o /dev/null -w "%{http_code}" "http://localhost:$APACHE_PORT" | grep -q "200"; then
        log_success "Apache berjalan di port $APACHE_PORT"
    else
        log_error "Apache tidak berjalan di port $APACHE_PORT"
    fi
    
    # Test WordPress
    if curl -s "http://localhost:$APACHE_PORT" | grep -q "WordPress"; then
        log_success "WordPress berjalan dengan baik"
    else
        log_error "WordPress tidak berjalan dengan baik"
    fi
    
    # Test login page
    if curl -s "http://localhost:$APACHE_PORT/wp-login.php" | grep -q "wp-login"; then
        log_success "Halaman login WordPress tersedia"
    else
        log_error "Halaman login WordPress tidak tersedia"
    fi
    
    # Test upload directory
    if [ -d "$WP_DIR/wp-content/uploads" ]; then
        log_success "Upload directory tersedia"
    else
        log_error "Upload directory tidak tersedia"
    fi
    
    check_command "Testing instalasi"
}

# Fungsi untuk menampilkan informasi instalasi
show_installation_info() {
    log_info "Menampilkan informasi instalasi"
    
    echo -e "\n${BLUE}=== INFORMASI INSTALASI VULNERABLE WEB ===${NC}"
    echo -e "${GREEN}✓${NC} Apache 2.4.52 berjalan di port $APACHE_PORT"
    echo -e "${GREEN}✓${NC} WordPress CMS terinstalasi"
    echo -e "${GREEN}✓${NC} MySQL database: $WP_DB_NAME"
    echo -e "${GREEN}✓${NC} Admin username: $WP_ADMIN_USER"
    echo -e "${GREEN}✓${NC} Admin password: $WP_ADMIN_PASS"
    echo -e "${GREEN}✓${NC} Admin email: $WP_ADMIN_EMAIL"
    echo -e "${GREEN}✓${NC} Website URL: http://localhost:$APACHE_PORT"
    echo -e "${GREEN}✓${NC} Login URL: http://localhost:$APACHE_PORT/wp-login.php"
    echo -e "${GREEN}✓${NC} Upload directory: $WP_DIR/wp-content/uploads"
    echo -e "${GREEN}✓${NC} Contact Form 7 terinstalasi (vulnerable)"
    echo -e "${GREEN}✓${NC} Kerentanan XSS plugin terinstalasi"
    echo -e "${GREEN}✓${NC} File sensitive tersedia di: $WP_DIR/sensitive-info.txt"
    echo -e "${GREEN}✓${NC} Log file: $LOG_FILE"
    echo -e "${BLUE}===============================================${NC}\n"
    
    echo -e "${YELLOW}PERINGATAN:${NC} Website ini dibuat untuk testing keamanan!"
    echo -e "${YELLOW}Jangan gunakan di lingkungan produksi!${NC}\n"
}

# Fungsi untuk cleanup
cleanup() {
    log_info "Melakukan cleanup"
    
    # Hapus file temporary
    run_command "rm -f /tmp/wordpress.tar.gz" "Hapus WordPress archive"
    run_command "rm -f /tmp/contact-form-7-vuln.zip" "Hapus Contact Form 7 archive"
    run_command "rm -rf /tmp/wordpress" "Hapus WordPress temp directory"
    
    check_command "Cleanup"
}

# Main function
main() {
    echo -e "${BLUE}=== INSTALASI VULNERABLE WEB APPLICATION ===${NC}"
    echo -e "Kriteria: Apache 2.4.52 + WordPress + Contact Form 7 + Kerentanan"
    echo -e "Port: $APACHE_PORT/tcp"
    echo -e "Username: $WP_ADMIN_USER"
    echo -e "${YELLOW}PERINGATAN: Website ini dibuat untuk testing keamanan!${NC}\n"
    
    # Cek root privileges
    check_root
    
    # Setup logging
    setup_logging
    
    log_info "Memulai instalasi vulnerable web application"
    
    # Update sistem
    update_system
    
    # Install dependencies
    install_dependencies
    
    # Configure Apache
    configure_apache
    
    # Configure MySQL
    configure_mysql
    
    # Install WordPress
    install_wordpress
    
    # Setup WordPress
    setup_wordpress
    
    # Install Contact Form 7
    install_contact_form7
    
    # Create vulnerabilities
    create_upload_vulnerability
    create_xss_vulnerability
    
    # Create victim user
    create_victim_user
    
    # Create sensitive files
    create_sensitive_files
    
    # Configure firewall
    configure_firewall
    
    # Test installation
    test_installation
    
    # Cleanup
    cleanup
    
    # Show installation info
    show_installation_info
    
    log_success "Instalasi vulnerable web application selesai!"
    log_info "Log file tersedia di: $LOG_FILE"
    
    if [ -s "$ERROR_LOG" ]; then
        log_warning "Terdapat error selama instalasi. Cek: $ERROR_LOG"
    fi
}

# Jalankan main function
main "$@"
