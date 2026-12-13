class profile::web_server{

   firewall{ '102 Allow Http':
     proto => 'tcp',
     dport => 80,
     action => 'accept'     
   }

   firewall{ '103 Allow Https':
     proto => 'tcp',
     dport => 443,
     action => 'accept'
   }


}
