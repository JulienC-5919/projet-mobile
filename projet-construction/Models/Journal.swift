import Foundation

// météo
struct Journal {
    let date: Date
    let meteo: Meteo
}

struct Meteo {
    let temperature: Double
    let windSpeed: Double
    let precipitation: Double
}