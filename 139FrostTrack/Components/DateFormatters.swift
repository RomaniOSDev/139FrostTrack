import Foundation

func formattedDate(_ date: Date) -> String {
    let fmt = DateFormatter()
    fmt.dateFormat = "MMMM d, yyyy"
    fmt.locale = Locale(identifier: "en_US")
    return fmt.string(from: date)
}

func formattedDateTime(_ date: Date) -> String {
    let fmt = DateFormatter()
    fmt.dateFormat = "MMM d, yyyy, HH:mm"
    fmt.locale = Locale(identifier: "en_US")
    return fmt.string(from: date)
}

func formattedShortDate(_ date: Date) -> String {
    let fmt = DateFormatter()
    fmt.dateFormat = "MM/dd/yyyy"
    return fmt.string(from: date)
}
