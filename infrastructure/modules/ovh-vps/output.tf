output "host" { value = ovh_vps.this.service_name }
output "ip" { value = one([for ip in data.ovh_vps.this.ips : ip if !strcontains(ip, ":")]) } # IPv4 only
