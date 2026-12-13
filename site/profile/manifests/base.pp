class profile::base{

	$message = lookup("profile::base::motd_message")
	$passwordHash = lookup("profile::base::sam_pwd")
	$ssh_service = lookup("profile::base::ssh_service",{'default_value'=>'sshd'})
	$ntp_package = lookup("profile::base::ntp_package")
	$ntp_service = lookup("profile::base::ntp_service")
	$ntp_config = lookup("profile::base::ntp_config")	
	$firewall_package = lookup("profile::base::firewall_package")
	$firewall_service = lookup("profile::base::firewall_service")
	$ports_allowed = lookup("profile::base::ports_allowed")


	package{'openssh-server':
		ensure => installed
	}

	package{ 'procps-ng':
		ensure => installed	
	}
	
	file{'/etc/motd':
		ensure=>file,
		owner=>'root',
		group=>'root',
		mode=>'0644',
		content=>epp("profile/motd.epp",{
		    'message'=>$message
		})
	}

	user{ 'sam':
		ensure=>present,
		managehome=>true,
		shell=>'/bin/bash',
		password=>$passwordHash	
	}

	file{ '/run/sshd':
		ensure=>directory,
		owner=>'root',
		group=>'root',
		mode=>'0755'	
	}

	file{ '/etc/ssh/sshd_config.d/00-fincore.conf':
		ensure=>file,
		owner=>'root',
		group=>'root',
		mode=>'0644',
		content=>@(CONFIG),
		PermitRootLogin no
		PasswordAuthentication yes
		X11Forwarding no
		CONFIG
		require=> Package['openssh-server']	
	}
    if $ssh_service == 'sshd'{
	
		exec { 'generate ssh host keys':
			command =>  '/usr/bin/ssh-keygen -A',
			creates => '/etc/ssh/ssh_host_rsa_key',
			before=> Service['sshd']		
		}
		service{ $ssh_service:
				ensure=>running,
				enable=>true,
				start => '/usr/sbin/sshd',
				hasstatus => false,
				status => '/usr/bin/pgrep -f "/usr/sbin/sshd"',
				require=> [
				 	Package['openssh-server'],
					File['/run/sshd']
				]	
			}
	}else{
		service{ $ssh_service:
			ensure=>running,
			enable=>true,
			require=> [
			 	Package['openssh-server'],
				File['/run/sshd']
			]	
		}
	}

	package{ $ntp_package:
		ensure=> installed
	}

	file{ $ntp_config:
		ensure=>file,
		owner=>'root',
		group=>'root',
		mode=>'0644',
		content => @("CONFIG"),
		# Managed by puppet
		pool pool.ntp.org iburst
		driftfile /var/lib/chrony/drift
		makestep 1.0.3
		rtcsync
		|CONFIG 
		require => Package[$ntp_package]	
	}
    if $ntp_service == 'chronyd'{
	service{ $ntp_service:
		ensure=> running,
		enable=> true,
		start => '/usr/sbin/chronyd -d -x -u chrony',
		hasstatus => false,
		status => '/usr/bin/pgrep -f "/usr/sbin/chronyd"',
		require=> Package[$ntp_package],
		subscribe=> File[$ntp_config]
	
	}
	
	}else{
	service{ $ntp_service:
		ensure=> running,
		enable=> true,
		require=> Package[$ntp_package],
		subscribe=> File[$ntp_config]
	
	}
	}

	package{$firewall_package:
		ensure=>installed
	}

  if $firewall_service == 'firewalld'{

	  package { 'dbus-daemon':
	  	ensure=>installed	  
	  }
	  file{ '/run/dbus':
	  	ensure => directory,
		owner => 'dbus',
		group => 'dbus',
		mode => '0755',
		require => Package['dbus-daemon']
	  
	  }
  	  exec { 'start dbus-deamon':
	  	command => '/usr/bin/dbus-daemon --system --fork',
		unless => '/usr/bin/pgrep -f "/usr/bin/dbus-daemon"',
		before => Service['firewalld'],
		require => File['/run/dbus']
	  
	  }
      service{$firewall_service:
				ensure=> running,
				enable=> true,
				start => '/usr/sbin/firewalld --nofork --nopid',
				hasstatus => false,
				status => '/usr/bin/pgrep -f "/usr/sbin/firewalld"',
				require => Package[$firewall_package]	
			}

  
  } else {
		  service{$firewall_service:
				ensure=> running,
				enable=> true,
				require => Package[$firewall_package]	
			}

  }
	

    if $firewall_package == 'ufw' {
			$ports_allowed.each |$port|{
				exec {	"allow port -${port}":
					command => "/usr/sbin/ufw allow ${port}/tcp",
					unless => '/usr/sbin/ufw status | grep -q "${port}/tcp"',
					require => Service['ufw']
					}
			
			}
	  
	}
	elsif $firewall_package == 'firewalld'{
		$ports_allowed.each |$port|{
				exec {	"allow port -${port}":
					command => "/usr/bin/firewall-cmd --permanent --add-port=${port}/tcp",
					unless => '/usr/bin/firewall-cmd --permanent --query-port=${port}/tcp',
					require => Service['firewalld']
					}
			
			}
	
	}
    
	
	

}
