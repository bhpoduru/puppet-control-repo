class profile::base{

	$message = lookup("profile::base::motd_message")
	$passwordHash = lookup("profile::base::sam_pwd")

	case $facts['os']['family']{
		'Debian':{
			$ssh_service = 'ssh'
		}
		'RedHat':{
			$ssh_service='sshd'
		}
		default:{
		 	fail("Unsupported OS family")
		}

	}

	package{'openssh-server':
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

	service{ $ssh_service:
		ensure=>running,
		enable=>true,
		require=> [
		 	Package['openssh-server'],
			File['/run/sshd']
		]
	
	}

	

}
