class Alert < ApplicationRecord
  belongs_to :device

  validates :metric_type, presence: true
  validates :value, presence: true
  validates :threshold, presence: true
end