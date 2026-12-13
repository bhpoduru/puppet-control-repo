node 'web01', 'web02', 'web03', 'web04' {
  include role::web_server
}

node 'db01.asia-south1-a.c.puppet-automation.internal','db02.asia-south1-a.c.puppet-automation.internal'{
  include role::db_server
}

node 'lb01.asia-south1-a.c.puppet-automation.internal','lb02.asia-south1-a.c.puppet-automation.internal'{
  include role::load_balancer
}
