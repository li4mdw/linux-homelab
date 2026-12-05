
Vagrant.configure("2") do |config|

  config.vm.box = "almalinux/9"

  {
    "gateway01" => "192.168.56.10",
    "infra01"   => "192.168.56.11",
    "server01"  => "192.168.56.12",
    "storage01" => "192.168.56.13"
  }.each do |name, ip|

    config.vm.define name do |node|

      node.vm.hostname = "#{name}.homelab.test"

      node.ssh.host = ip
      node.ssh.port = 22

      node.vm.network "private_network",
        ip: ip,
        auto_config: true

      if name == "gateway01"
        node.vm.network "public_network",
          bridge: "TP-Link Wireless USB Adapter"
      end

      if name == "storage01"
        node.vm.disk :disk, size: "100GB", name: "storage01-data"
      end

      node.vm.provider "virtualbox" do |vb|
        vb.memory = name == "server01" ? 3072 : 2048
        vb.cpus = 2

      end
    end
  end
end
