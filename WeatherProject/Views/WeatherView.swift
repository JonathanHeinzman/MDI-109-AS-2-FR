//
//  WeatherView.swift
//  WeatherProject
//
//  Created by Jonathan Heinzman on 7/18/26.
//

import SwiftUI

struct WeatherView: View {
    
    @StateObject var VM: WeatherViewModel = WeatherViewModel()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                
                Text("Weather App")
                    .font(.largeTitle)
                    .bold()
                
                TextField("Enter City Name", text: $VM.searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                
                Button {
                    Task {
                        await VM.searchWeather()
                    }
                } label: {
                    Text("Get Weather")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundStyle(.white)
                        .background(.blue)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .disabled(VM.isLoading)
                
                if VM.isLoading {
                    ProgressView("Loading Weather...")
                }
                
                if !VM.errorMessage.isEmpty {
                    Text(VM.errorMessage)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                
                if !VM.cityName.isEmpty && VM.errorMessage.isEmpty {
                    
                    VStack(spacing: 12) {
                        
                        Image(systemName: "cloud.sun.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(.blue)
                        
                        Text(VM.cityName)
                            .font(.title)
                            .bold()
                        
                        Text(VM.temperatureText)
                            .font(.title2)
                        
                        Text(VM.humidityText)
                        
                        Text(VM.windText)
                        
                        Text(VM.conditionText)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.gray.opacity(0.15))
                    .cornerRadius(15)
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding(.top)
        }
    }
}

#Preview {
    WeatherView()
}
