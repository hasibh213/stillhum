import Foundation

enum MeditationDuration: Int, CaseIterable, Identifiable {
    case min1 = 60
    case min2 = 120
    case min3 = 180
    case min4 = 240
    case min5 = 300
    case min10 = 600
    case min15 = 900
    case min20 = 1200
    case min25 = 1500
    case min30 = 1800
    case min35 = 2100
    case min40 = 2400
    case min45 = 2700
    case min50 = 3000
    case min55 = 3300
    case min60 = 3600
    case min65 = 3900
    case min70 = 4200
    case min75 = 4500
    case min80 = 4800
    case min85 = 5100
    case min90 = 5400
    case min95 = 5700
    case min100 = 6000
    case min105 = 6300
    case min110 = 6600
    case min115 = 6900
    case min120 = 7200

    var id: Int { rawValue }

    var displayString: String {
        let minutes = self.rawValue / 60
        return "\(minutes) min"
    }
}
