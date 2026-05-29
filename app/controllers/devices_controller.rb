class DevicesController < ApplicationController
  def index
    @devices = Device.all.map do |device|
      device.status = device.current_status
      device
    end
  end

  def show
    @device = Device.find(params[:id])
    @snapshots = @device.metric_snapshots.order(recorded_at: :desc).limit(20)
    @alerts = @device.alerts.order(triggered_at: :desc).limit(10)
  end

  def new
    @device = Device.new
  end

  def create
    @device = Device.new(device_params)
    if @device.save
      redirect_to @device, notice: "Device registered successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def device_params
    params.require(:device).permit(:name, :hostname)
  end
end