class WeatherController < ApplicationController
  require 'httparty'
  
  def index
    @query = params[:q]&.strip

    if @query.present?
      begin
        api_key = Rails.application.credentials.dig(:openweather, :api_key) || ENV['OPENWEATHER_API_KEY']

        if api_key.blank?
          @error = "API Key missing - add it to credentials or set OPENWEATHER_API_KEY"
          return
        end

        url = "https://api.openweathermap.org/data/2.5/weather"

        response = HTTParty.get(url, query: { q: @query, appid: api_key, units: 'metric' })

        if response.success?
          @weather = response.parsed_response.with_indifferent_access
        else 
          @error = response.parsed_response["message"] || "Unable to retrieve weather"
        end
      rescue => e
        Rails.logger.info("Weather fetch error: #{e.message}")
        @error = "Something went wrong fetching weather (check logs)"
      end
    end
  end
end