class profile::db_server{
   
    firewall{ '120 Allow PostgreSQL':
      proto => 'tcp',
      dport => 5432,
      source => '172.18.0.0/16',
      action => 'accept'
    }
  
}
