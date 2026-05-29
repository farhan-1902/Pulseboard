class MetricSnapshot < ApplicationRecord
  include ActionView::RecordIdentifier
  belongs_to :device

  validates :cpu_percent, presence: true, numericality: { in: 0..100 }
  validates :memory_percent, presence: true, numericality: { in: 0..100 }
  validates :disk_percent, presence: true, numericality: { in: 0..100 }

  before_create :set_recorded_at

  after_create_commit :broadcast_device_update

  private

  def set_recorded_at
    self.recorded_at ||= Time.current
  end

  def broadcast_device_update
    broadcast_replace_to(
      "devices",
      target: dom_id(device),
      partial: "devices/device",
      locals: { device: device }
    )
  end
end