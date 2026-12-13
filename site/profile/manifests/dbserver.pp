class profile::dbserver{
    $web_ips = lookup("profile::dbserver::web_ips")

    $web_ips.each |$ip| {

    firewall{ '120 Allow PostgreSQL':
      proto => 'tcp',
      dport => 5432,
      source => $ip,
      action => 'accept'
    }
  }
}
