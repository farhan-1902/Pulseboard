class Device < ApplicationRecord
  has_many :metric_snapshots, dependent: :destroy
  has_many :alerts, dependent: :destroy

  validates :name, presence: true
  validates :hostname, presence: true, uniqueness: true
  validates :api_key, presence: true, uniqueness: true

  before_validation :generate_api_key, on: :create

  def current_status
    latest = metric_snapshots.order(recorded_at: :desc).first
    return "unknown" unless latest

    if latest.cpu_percent > 90 || latest.memory_percent > 90
      "critical"
    elsif latest.cpu_percent > 70 || latest.memory_percent > 70
      "warning"
    else
      "healthy"
    end
  end

  private

  def generate_api_key
    self.api_key = SecureRandom.hex(16)
  end
end