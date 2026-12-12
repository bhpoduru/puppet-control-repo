class profile::base{

	$message = lookup("profile::base::motd_message")
	
	file{'/etc/motd':
		ensure=>file,
		owner=>'root',
		group=>'root',
		mode=>'0644',
		content=>epp("/profile/motd.epp",{
		    'message'=>$message
		})


	}

}