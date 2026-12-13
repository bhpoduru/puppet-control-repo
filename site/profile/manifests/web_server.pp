class profile::web_server{

   $source = lookup("profile::base::source")
   $ports_allowed = lookup("profile::webserver::ports_allowed")
   $firewall_package = lookup("profile::base::firewall_package")

       if $firewall_package == 'ufw' {
			$ports_allowed.each |$port|{
            $rule = "allow from ${source} to any port ${port} proto tcp"
				exec {	"allow port -${port}":
					command => "/usr/sbin/ufw allow ${rule}",
					unless => '/usr/sbin/ufw status | grep -Fq "${port}/tcp"',
					require => Service['ufw']
					}
			
			}
	  
	}
	elsif $firewall_package == 'firewalld'{
		$ports_allowed.each |$port|{
         $rule = "rule family='ipv4' source address='${source}' port port='${port}' protocol='tcp' accept  "
				exec {	"allow port -${port}":
					command => "/usr/bin/firewall-cmd --permanent --add-rich-rule='${rule}'",
					unless => "/usr/bin/firewall-cmd --permanent --query-rich-rule='${rule}'",
					require => Service['firewalld']
					}
			
			}
	
	}


}
