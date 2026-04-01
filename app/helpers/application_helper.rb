module ApplicationHelper
  def intervention_alert_level(intervention)
    # Colore la timeline selon la catégorie (pas vraiment un niveau d'alerte,
    # mais une couleur thématique par type)
    case intervention.category
    when "technical_control", "insurance" then "warn"
    when "tires_front", "tires_rear"      then "info"
    when "oil_change", "brakes"           then "ok"
    else "neutral"
    end
  end

  def days_label(days)
    return "EXPIRÉ" if days < 0
    return "AUJOURD'HUI" if days == 0
    "#{days} JOUR#{"S" if days > 1}"
  end

  def alert_level_label(level)
    case level.to_sym
    when :danger  then "⚠ URGENT"
    when :warning then "! BIENTÔT"
    else               "✓ OK"
    end
  end
end
