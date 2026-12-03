
Vagrant.configure("2") do |config|

  config.vm.box = "almalinux/9"

  {
    "infra01"   => "192.168.56.11",
    "server01"  => "192.168.56.12",
    "storage01" => "192.168.56.13"
  }.each do |name, ip|

    config.vm.define name do |node|

      node.vm.hostname = "#{name}.homelab.test"

      node.vm.network "private_network",
        ip: ip,
        auto_config: true

      node.vm.provider "virtualbox" do |vb|
        vb.memory = name == "server01" ? 3072 : 2048
        vb.cpus = 2
      end

    end
  end
end
