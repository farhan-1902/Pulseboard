# Clear existing data
Alert.destroy_all
MetricSnapshot.destroy_all
Device.destroy_all

# Create devices
devices = [
  { name: "Production Server", hostname: "prod-01.internal" },
  { name: "Staging Server", hostname: "staging-01.internal" },
  { name: "Database Node", hostname: "db-01.internal" },
  { name: "Worker Node", hostname: "worker-01.internal" }
]

devices.each do |d|
  device = Device.create!(name: d[:name], hostname: d[:hostname])

  # Generate 20 metric snapshots per device over last 2 hours
  20.times do |i|
    cpu    = rand(20.0..95.0).round(2)
    memory = rand(30.0..92.0).round(2)
    disk   = rand(40.0..88.0).round(2)

    snapshot = device.metric_snapshots.create!(
      cpu_percent:    cpu,
      memory_percent: memory,
      disk_percent:   disk,
      recorded_at:    Time.current - (20 - i).minutes
    )

    # Create alerts if thresholds exceeded
    { cpu_percent: 85.0, memory_percent: 85.0, disk_percent: 90.0 }.each do |metric, threshold|
      value = snapshot.send(metric)
      if value > threshold
        device.alerts.create!(
          metric_type:  metric.to_s,
          value:        value,
          threshold:    threshold,
          triggered_at: snapshot.recorded_at
        )
      end
    end
  end

  puts "Created #{device.name} with API key: #{device.api_key}"
end

puts "Seeded #{Device.count} devices, #{MetricSnapshot.count} snapshots, #{Alert.count} alerts"