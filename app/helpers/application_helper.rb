module ApplicationHelper
  def initials_from(name)
    return "" if name.blank?
    parts = name.strip.split
    if parts.size >= 2
      "#{parts.first[0]}#{parts.last[0]}".upcase
    else
      parts.first[0, 2].upcase
    end
  end
end
