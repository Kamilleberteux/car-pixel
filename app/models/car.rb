class Car < ApplicationRecord
  belongs_to :user
  has_many :interventions, dependent: :destroy

  COLORS = %w[red blue green yellow white black gray orange].freeze
  ALERT_DAYS_DANGER = 30
  ALERT_DAYS_WARN   = 90

  validates :name,  presence: true
  validates :color, inclusion: { in: COLORS }
  validates :mileage, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # ─── Statut d'alerte ───────────────────────────────────────────────────────

  # Retourne :danger, :warn, ou :ok selon les jours restants
  def alert_status_for(date)
    return :danger if date.nil?

    days = (date - Date.today).to_i
    if days <= ALERT_DAYS_DANGER
      :danger
    elsif days <= ALERT_DAYS_WARN
      :warn
    else
      :ok
    end
  end

  def insurance_status        = alert_status_for(insurance_expiry)
  def technical_control_status = alert_status_for(next_technical_control)
  def front_tires_status      = tires_status(front_tires_changed_at)
  def rear_tires_status       = tires_status(rear_tires_changed_at)

  # Score de santé global 0–100
  def health_score
    statuses = [
      insurance_status,
      technical_control_status,
      front_tires_status,
      rear_tires_status
    ]
    danger_count = statuses.count(:danger)
    warn_count   = statuses.count(:warn)
    score = 100 - (danger_count * 25) - (warn_count * 10)
    [score, 0].max
  end

  def health_level
    score = health_score
    if score >= 75 then :ok
    elsif score >= 40 then :warn
    else :danger
    end
  end

  # ─── Prochaines échéances (pour la timeline) ───────────────────────────────

  def upcoming_alerts
    alerts = []

    if insurance_expiry.present?
      alerts << {
        title:    "Renouvellement assurance",
        category: "insurance",
        date:     insurance_expiry,
        status:   insurance_status,
        days:     (insurance_expiry - Date.today).to_i
      }
    end

    if next_technical_control.present?
      alerts << {
        title:    "Contrôle technique",
        category: "technical_control",
        date:     next_technical_control,
        status:   technical_control_status,
        days:     (next_technical_control - Date.today).to_i
      }
    end

    if front_tires_changed_at.present?
      next_front = front_tires_changed_at + 2.years
      alerts << {
        title:    front_snow_tires ? "Changer pneus avant (neige)" : "Vérifier pneus avant",
        category: "tires_front",
        date:     next_front,
        status:   tires_status(front_tires_changed_at),
        days:     (next_front - Date.today).to_i
      }
    end

    if rear_tires_changed_at.present?
      next_rear = rear_tires_changed_at + 2.years
      alerts << {
        title:    rear_snow_tires ? "Changer pneus arrière (neige)" : "Vérifier pneus arrière",
        category: "tires_rear",
        date:     next_rear,
        status:   tires_status(rear_tires_changed_at),
        days:     (next_rear - Date.today).to_i
      }
    end

    alerts.sort_by { |a| a[:days] }
  end

  private

  # Les pneus sont à changer tous les 2 ans ou 40 000 km (simplifié : 2 ans)
  def tires_status(changed_at)
    return :danger if changed_at.nil?

    next_change = changed_at + 2.years
    alert_status_for(next_change)
  end
end
