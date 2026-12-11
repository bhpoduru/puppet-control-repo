class profile::base{


	file{'/tmp/fincore.txt':
		ensure=>file
		content=>"Managed by puppet r10k"


	}

}