class profile::load_balancer{
    firewall{ '110 Allow Http':
        proto => 'tcp',
        dport => 80,
        action => 'accept'      
    }
    
    firewall{ '111 Allow Https':
        proto => 'tcp',
        dport => 443,
        action => 'accept'      
    }


    
}
