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
        NavigationStack{
            VStack{
                
                TextField("Enter City Name", text: $VM.searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                
                Button("Get Weather"){
                    Task {
                        await VM.searchWeather()
                    }
                }
                
                if(VM.isLoading){
                    ProgressView()
                }
                
                if(!VM.errorMessage.isEmpty){
                    Text(VM.errorMessage)
                }
                
                if !VM.cityName.isEmpty{
                    VStack{
                        Text(VM.cityName)
                        Text(VM.temperatureText)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Weather")
        }
    }
}

#Preview {
    WeatherView()
}
