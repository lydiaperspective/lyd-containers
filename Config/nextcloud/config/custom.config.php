<?php
// Extra Nextcloud settings, merged on top of config.php.
// Lives in /var/lydsrv/Config/nextcloud/config/ (mounted at /var/www/html/config).
$CONFIG = [
  'default_phone_region' => 'CA',
  'default_locale' => 'en_CA',
  'default_timezone' => 'America/Halifax',
  'maintenance_window_start' => 6,      // heavy jobs run 06:00 UTC (= 02:00 Halifax in ADT)
  'memcache.local' => '\\OC\\Memcache\\APCu',
  'memcache.distributed' => '\\OC\\Memcache\\Redis',
  'memcache.locking' => '\\OC\\Memcache\\Redis',
  'redis' => ['host' => 'redis', 'port' => 6379],
  'filelocking.enabled' => true,
];
