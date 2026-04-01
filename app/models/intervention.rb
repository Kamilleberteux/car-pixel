class Intervention < ApplicationRecord
  belongs_to :car

  CATEGORIES = %w[oil tires_front tires_rear brakes technical_control insurance other].freeze
  CATEGORY_LABELS = {
    "oil"               => "Vidange / Huile",
    "tires_front"       => "Pneus avant",
    "tires_rear"        => "Pneus arrière",
    "brakes"            => "Freins",
    "technical_control" => "Contrôle technique",
    "insurance"         => "Assurance",
    "other"             => "Autre"
  }.freeze

  CATEGORY_ICONS = {
    "oil"               => "🛢",
    "tires_front"       => "⬤",
    "tires_rear"        => "⬤",
    "brakes"            => "🔴",
    "technical_control" => "🔧",
    "insurance"         => "📋",
    "other"             => "⚙"
  }.freeze

  validates :title,    presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :done_at,  presence: true
  validates :mileage_at, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :recent, -> { order(done_at: :desc) }
  scope :by_category, ->(cat) { where(category: cat) }

  def label = CATEGORY_LABELS[category] || category.humanize
  def icon  = CATEGORY_ICONS[category] || "⚙"
end
