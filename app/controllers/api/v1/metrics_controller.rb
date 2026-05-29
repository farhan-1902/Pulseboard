module Api
  module V1
    class MetricsController < ApplicationController
      skip_before_action :verify_authenticity_token
      before_action :authenticate_device

      def create
        snapshot = @device.metric_snapshots.create!(
          cpu_percent: params[:cpu_percent],
          memory_percent: params[:memory_percent],
          disk_percent: params[:disk_percent]
        )

        check_and_create_alerts(snapshot)

        render json: { status: "ok", snapshot_id: snapshot.id }, status: :created
      end

      private

      def authenticate_device
        @device = Device.find_by(api_key: request.headers["X-Api-Key"])
        render json: { error: "Unauthorized" }, status: :unauthorized unless @device
      end

      def check_and_create_alerts(snapshot)
        thresholds = { cpu_percent: 85.0, memory_percent: 85.0, disk_percent: 90.0 }

        thresholds.each do |metric, threshold|
          value = snapshot.send(metric)
          if value > threshold
            @device.alerts.create!(
              metric_type: metric.to_s,
              value: value,
              threshold: threshold,
              triggered_at: Time.current
            )
          end
        end
      end
    end
  end
end