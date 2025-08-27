class LocationsController < ApplicationController
  include HTTParty
  base_uri "https://weather.googleapis.com/v1/forecast/days:lookup"

  def search

  end

  def result
    zipcode = params[:zipcode]
    country = params[:country] || "IN"

    @weather = WeatherService.fetch_weather(zipcode, country)
    debugger
    if @weather
      @weather[:location] = params["location"]
      Rails.logger.info "Retrieved weather: #{@weather.inspect}"
    else
      render json: { error: "Unable to fetch weather" }, status: :bad_request
    end
  end
end
