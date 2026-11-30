require_relative 'lib/linky/linky_meter'

# Fork-only extension: kept out of lib/linky/linky_meter.rb so merges from upstream stay conflict-free
module Linky
  class LinkyMeter
    # Off-peak (HC) schedule programmed in the meter, as returned by Enedis, e.g.
    # [{ "saison": "ANNUELLE", "programmationHoraireHC": "22h-6h" }, ...]
    def get_off_peak_hours
      url = "/mes-prms-part/api/private/v2/personnes/#{@av2_interne_id}/prms/#{@prm_id}?embed=SITCOM&embed=SYNCON"
      page = @agent.get(url)
      raise('Unable to retrieve meter information') if page.code != '200'

      schedule = JSON.parse(page.body).dig('situationComptageDto', 'programmationHoraireCompteur')
      raise('No off-peak schedule found for this meter') if schedule.nil?

      schedule
    end
  end
end

username = ENV['LINKY_USERNAME']
password = ENV['LINKY_PASSWORD']
authentication_cookie = ENV['LINKY_COOKIE_INTERNAL_AUTH_ID']
LOG = (ENV['DEBUG'] === 'true')

begin
  linky = Linky::LinkyMeter.new(LOG)
  linky.connect(username, password, authentication_cookie)

  puts JSON.generate({ offPeakHours: linky.get_off_peak_hours })
rescue StandardError => e
  # Print a JSON error instead of an empty body, so the caller knows Enedis answered and does not retry
  warn e.full_message
  puts JSON.generate({ error: e.message })
  exit 1
end
