class profile::base{

	$message = lookup("profile::base::motd_message")
	$passwordHash = lookup("profile::base::sam_pwd")
	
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

}
