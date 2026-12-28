
Vagrant.configure("2") do |config|

  config.vm.synced_folder ".", "/vagrant", disabled: true

  config.vm.box = "almalinux/9"

  {
    "gateway01" => "192.168.56.10",
    "infra01"   => "192.168.56.11",
    "storage01" => "192.168.56.13",
    "server01"  => "192.168.56.12",
    "k3s01"     => "192.168.56.14",
    "k3s02"     => "192.168.56.15",
    "k3s03"     => "192.168.56.16"
  }.each do |name, ip|

    config.vm.define name do |node|

      node.vm.hostname = "#{name}.homelab.test"

      unless name.start_with?("k3s")
        node.ssh.host = ip
        node.ssh.port = 22
      end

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
        vb.memory = { "server01" => 3072, "k3s01" => 4096, "k3s02" => 4096, "k3s03" => 4096 }.fetch(name, 2048)
        vb.cpus = 2

      end
    end
  end
end
