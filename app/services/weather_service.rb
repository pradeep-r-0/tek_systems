# app/services/weather_service.rb
require 'httparty'

class WeatherService
  include HTTParty

  def self.fetch_weather(zipcode, country = "IN")
    api_key = ENV['OPENWEATHERMAP_API_KEY']
    key = "weather:#{zipcode},#{country}"  # Redis cache key
    cached = Rails.cache.read(key)
    if cached
      Rails.logger.info "✅ Cache hit for #{zipcode}"
      cached.merge!(fromCache: true)
      return cached
    end

    Rails.logger.info "🌐 Fetching weather from API for #{zipcode}"
    response = HTTParty.get("https://api.openweathermap.org/data/2.5/weather", query: {
                              zip: "#{zipcode},#{country}",
                              units: "metric",
                              appid: api_key
                            })

    if response.success?
        lat = response["coord"]["lat"]
        lon = response["coord"]["lon"]

        forecast = HTTParty.get("https://api.openweathermap.org/data/2.5/forecast", query: {
                                  lat: lat,
                                  lon: lon,
                                  exclude: "minutely,hourly,alerts",
                                  units: "metric",
                                  appid: api_key
                                })
        weather_info = forecast["list"][0]
        # considering only 24 hr data to derive min and max
        sorted_forecast = forecast["list"][0...8].sort_by{|hash| hash["main"]["temp_min"]}
        

        curated_response = {
                              location: nil, #later assigned in the controller
                              zipcode: zipcode,
                              temperature: response["main"]["temp"],
                              temp_min: sorted_forecast[0]["main"]["temp_min"],
                              temp_max: sorted_forecast[-1]["main"]["temp_max"],
                              description: response["weather"][0]["description"].titleize,
                              fetched_at: Time.now.in_time_zone("Chennai"),
                              fromAPI: true
                            }

      # Cache result for 30 minutes
      Rails.cache.write(key, curated_response, expires_in: 30.minutes)

      return curated_response
    else
      Rails.logger.error "Weather API failed: #{response.parsed_response}"
      nil
    end
  end
end
