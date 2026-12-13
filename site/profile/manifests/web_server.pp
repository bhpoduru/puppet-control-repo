class profile::web_server{

   $source = lookup("profile::base::source")
   $ports_allowed = lookup("profile::webserver::ports_allowed")
   $firewall_package = lookup("profile::base::firewall_package")


}
