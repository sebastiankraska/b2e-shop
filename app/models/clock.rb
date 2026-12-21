# A time as the shop says it: "18:13" today, "19.12. 02:00" on any other day.
module Clock
  def self.at(time) = I18n.l(time, format: time.today? ? :clock : :day_and_clock)
end
