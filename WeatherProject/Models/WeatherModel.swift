//
//  WeatherModel.swift
//  WeatherProject
//
//  Created by Jonathan Heinzman on 7/18/26.
//


// Challenge 1:
// Create a model that parses the location, we need the following fields
// NAME, LATITUDE, LONGITUDE
// HINT: Are we getting only one location? or multiple locations? when we call the API

// MARK: Geocoding (City -> Latitiude / Longitude)
import Foundation

struct WeatherModel: Codable {
    let name: String
    let latitude: Double
    let longitude: Double
}

struct GeocodingResponse: Codable {
    let results: [WeatherModel]?
}


// EVERY {} = Model

// MARK: Weather -> (Latitude/Longitude) -> Current Weather

struct ForecastResponse: Codable {
    let current_weather: CurrentWeather
}

struct CurrentWeather: Codable {
    let temperature: Double
    let windspeed: Double
    let weathercode: Int
    let time: String
}
