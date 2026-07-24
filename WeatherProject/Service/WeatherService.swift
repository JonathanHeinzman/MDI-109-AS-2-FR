//
//  WeatherService.swift
//  WeatherProject
//
//  Created by Jonathan Heinzman on 7/18/26.
//

// HANDLE ERRORS BY CREATING OUR OWN ERROR HANDLER TYPE

import Foundation


enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case badStatusCode(statusCode: Int)
    case noResults
}


class WeatherService {
    
    func fetchCurrentWeather(forCity City: String) async throws -> (cityName: String, weather: CurrentWeather) {
        
        let weatherModel: WeatherModel = try await fetchCoordinates(forCity: City)
        let currentWeather: CurrentWeather = try await fetchWeather(latitude: weatherModel.latitude, longitude: weatherModel.longitude)
        
    return (weatherModel.name, currentWeather)
        
    }

    // MARK: - Step 1: City -> Coordinates
    // ASYNC = FOR ALL THE FUNCTIONS THAT NEED A LILBIT OF TIME TO BE COMPLETED
    // THROWS - FOR ANY FUNCTION THAT CAN RETURN OR EXECUTE ERRORS

    private func fetchCoordinates(forCity city: String) async throws -> WeatherModel{
        
        // Base URL
        var urlComponents: URLComponents? = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
        
        // BECAUSE IT IS OPTIONAL WE NEED TO MAKE SURE THERE IS SOMETHING
        if(urlComponents == nil) {
            throw NetworkError.invalidURL
        }
        
        // URLCOMPONENTS ITS USED TO SAFELY BUILD URLS
        urlComponents?.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        
        // "https://geocoding-api.open-meteo.com/v1/search&name=Sandiego&count=1&en=en&format=json"
        
        // CREATE THE FINAL URL
        let url:URL? = urlComponents?.url
        
        if url == nil {
            throw NetworkError.invalidURL
        }
        
        // Fetch Informaation based on the prev URL / call the API
        // PERFORM CALL
        let data : Data = try await performAPICall(url: url!)
        
        let decoder:JSONDecoder = JSONDecoder()
        
        let response: GeocodingResponse = try decoder.decode(GeocodingResponse.self, from: data)
        
        if let results:[WeatherModel] = response.results {
            if let firstResult:WeatherModel = results.first {
                return firstResult
            }
        }
        throw NetworkError.noResults
    }

    private func fetchWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather{
        
        var urlComponents: URLComponents? = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        
        // BECAUSE IT IS OPTIONAL WE NEED TO MAKE SURE THERE IS SOMETHING
        if (urlComponents == nil) {
            throw NetworkError.invalidURL
        }
        
        // https://api.open-meteo
        urlComponents?.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current_weather", value: "true"),
            URLQueryItem(name: "timezone", value: "auto"),
            
        ]
        
        let url:URL? = urlComponents?.url
        
        if url == nil {
            throw NetworkError.invalidURL
        }
        
        let data:Data = try await performAPICall(url: url!)
        
        let decoder:JSONDecoder = JSONDecoder()
        
        
        let response: ForecastResponse = try decoder.decode(ForecastResponse.self, from: data)
        
        return response.current_weather
        
    }


    private func performAPICall(url:URL) async throws -> Data{
        
        // STEP 1: Create a URlSession (the tool that makes network requests)
        let session:URLSession = URLSession.shared
        
        // STEP 2: Send a GET request to the URL and wait for the server to respond

        let results: (Data, URLResponse) = try await session.data(from: url)
        
        // STEP 3: Split the result into : Data & response
        
        let data:Data = results.0
        let response:URLResponse = results.1
        
        // STEP 4: We want an HTTP response so we can read the status code
        
        if let httpResponse = response as? HTTPURLResponse {
            
            // Step 5: Get the status code from the response
            
            let statusCode:Int = httpResponse.statusCode
            
            // STEP 6: Only treat 200-299 as success
            
            if statusCode < 200 || statusCode > 299 {
                throw NetworkError.badStatusCode(statusCode: statusCode)
            }
            
            // STEP 7: If everything is successful, return the data
            
            return data
            
            
        }
        
        throw NetworkError.invalidResponse
        
    }

}
