namespace :simulate do
  desc "Simulate devices sending metrics every 5 seconds"
  task :run => :environment do
    require 'net/http'
    require 'json'

    puts "Starting simulation... Press Ctrl+C to stop"

    loop do
      Device.all.each do |device|
        cpu    = rand(20.0..99.0).round(2)
        memory = rand(30.0..95.0).round(2)
        disk   = rand(40.0..88.0).round(2)

        uri = URI("http://localhost:3000/api/v1/metrics")
        http = Net::HTTP.new(uri.host, uri.port)
        request = Net::HTTP::Post.new(uri.path, {
          "Content-Type"  => "application/json",
          "X-Api-Key"     => device.api_key
        })
        request.body = { cpu_percent: cpu, memory_percent: memory, disk_percent: disk }.to_json
        http.request(request)

        puts "#{device.name} — CPU: #{cpu}% | MEM: #{memory}% | DISK: #{disk}%"
      end

      sleep 5
    end
  end
end