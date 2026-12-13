node 'web01', 'web02', 'web03', 'web04' {
  include role::web_server
}

node 'db01','db02'{
  include role::db_server
}

node 'lb01','lb02'{
  include role::load_balancer
}

node default{
 
}
