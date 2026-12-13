class profile::dbserver{
   
    firewall{ '120 Allow PostgreSQL':
      proto => 'tcp',
      dport => 5432,
      source => '172.18.0.0/16',
      action => 'accept'
    }
  
}
