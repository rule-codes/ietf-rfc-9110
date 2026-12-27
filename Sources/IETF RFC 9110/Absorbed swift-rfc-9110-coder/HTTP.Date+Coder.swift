public import IETF_RFC_5322

extension IETF.RFC.`9110`.Field.Value {

    public init(dateTime: IETF.RFC.`5322`.DateTime) {
        self.init(unchecked: imfFixdate(dateTime))
    }

    public init(lastModified: IETF.RFC.`5322`.DateTime, date: IETF.RFC.`5322`.DateTime) {
        self.init(dateTime: min(lastModified, date))
    }

    public func dateTime(now: IETF.RFC.`5322`.DateTime) -> IETF.RFC.`5322`.DateTime? {
        dateTime(reference: now)
    }

    func dateTime(reference: IETF.RFC.`5322`.DateTime?) -> IETF.RFC.`5322`.DateTime? {
        parseHTTPDate(text, now: reference)
    }
}

extension IETF.RFC.`9110`.Field {

    public init(dateTime: IETF.RFC.`5322`.DateTime, name: Name = .date) {
        self.init(name: name, value: Value(dateTime: dateTime))
    }

    public func dateTime(now: IETF.RFC.`5322`.DateTime) -> IETF.RFC.`5322`.DateTime? {
        value.dateTime(now: now)
    }
}

private func imfFixdate(_ dateTime: IETF.RFC.`5322`.DateTime) -> String {
    let components = dateTime.withTimezone(offsetSeconds: 0).components
    var text = ""
    text.reserveCapacity(29)
    for (weekday, name) in zip(0..., IETF.RFC.`5322`.DateTime.dayNames) where weekday == components.weekday { text += name }
    text += ", "
    append(components.day, width: 2, to: &text)
    text += " "
    for (month, name) in zip(1..., IETF.RFC.`5322`.DateTime.monthNames) where month == components.month { text += name }
    text += " "
    append(components.year, width: 4, to: &text)
    text += " "
    append(components.hour, width: 2, to: &text)
    text += ":"
    append(components.minute, width: 2, to: &text)
    text += ":"
    append(components.second, width: 2, to: &text)
    text += " GMT"
    return text
}

private func append(_ value: Int, width: Int, to text: inout String) {
    let digits = String(value)
    var length = digits.utf8.count
    while length < width {
        text += "0"
        length += 1
    }
    text += digits
}

private func parseHTTPDate(_ string: String, now: IETF.RFC.`5322`.DateTime?) -> IETF.RFC.`5322`.DateTime? {
    if let comma = string.firstIndex(of: ",") {

        let fields = string[string.index(after: comma)...]
            .split(whereSeparator: isHTTPDateSpace)
            .map(String.init)

        if let first = fields.first, first.contains("-") {
            guard let now else { return nil }
            return parseRFC850Date(fields, now: now)
        }
        return parseIMFFixdate(fields)
    }

    let fields = string.split(whereSeparator: isHTTPDateSpace).map(String.init)
    return parseAsctimeDate(fields)
}

private func parseIMFFixdate(_ fields: [String]) -> IETF.RFC.`5322`.DateTime? {
    guard fields.count == 5, fields[4] == "GMT" else { return nil }
    guard
        let day = Int(fields[0]),
        let month = monthNumber(fields[1]),
        let year = Int(fields[2]), fields[2].count == 4,
        let time = parseTimeOfDay(fields[3])
    else { return nil }
    return gmtDateTime(year: year, month: month, day: day, time: time)
}

private func parseRFC850Date(_ fields: [String], now: IETF.RFC.`5322`.DateTime) -> IETF.RFC.`5322`.DateTime? {
    guard fields.count == 3, fields[2] == "GMT" else { return nil }
    let date = fields[0].split(separator: "-", omittingEmptySubsequences: false).map(String.init)
    guard
        date.count == 3,
        let day = Int(date[0]),
        let month = monthNumber(date[1]),
        date[2].count == 2, let twoDigitYear = Int(date[2]),
        let time = parseTimeOfDay(fields[1])
    else { return nil }

    let year = fullYear(twoDigitYear, month: month, day: day, time: time, now: now)
    return gmtDateTime(year: year, month: month, day: day, time: time)
}

private func fullYear(
    _ twoDigitYear: Int,
    month: Int,
    day: Int,
    time: (hour: Int, minute: Int, second: Int),
    now: IETF.RFC.`5322`.DateTime
) -> Int {
    let present = now.withTimezone(offsetSeconds: 0).components
    let limit = present.year &+ 50
    let distance = ((limit &- twoDigitYear) % 100 &+ 100) % 100
    guard distance == 0 else { return limit &- distance }
    let asked = (month, day, time.hour, time.minute, time.second)
    let bound = (present.month, present.day, present.hour, present.minute, present.second)
    return asked > bound ? limit &- 100 : limit
}

private func parseAsctimeDate(_ fields: [String]) -> IETF.RFC.`5322`.DateTime? {
    guard fields.count == 5 else { return nil }
    guard
        let month = monthNumber(fields[1]),
        let day = Int(fields[2]),
        let time = parseTimeOfDay(fields[3]),
        let year = Int(fields[4]), fields[4].count == 4
    else { return nil }
    return gmtDateTime(year: year, month: month, day: day, time: time)
}

private func parseTimeOfDay(_ field: String) -> (hour: Int, minute: Int, second: Int)? {
    let parts = field.split(separator: ":", omittingEmptySubsequences: false)
    guard parts.count == 3 else { return nil }
    guard let hour = Int(parts[0]), let minute = Int(parts[1]), let second = Int(parts[2]) else { return nil }
    return (hour, minute, second)
}

private func monthNumber(_ name: String) -> Int? {
    IETF.RFC.`5322`.DateTime.monthNames.firstIndex(of: name).map { $0 &+ 1 }
}

private func gmtDateTime(
    year: Int,
    month: Int,
    day: Int,
    time: (hour: Int, minute: Int, second: Int)
) -> IETF.RFC.`5322`.DateTime? {
    guard (0...9999).contains(year) else { return nil }
    let isLeapSecond = time.second == 60
    do {
        let moment = try IETF.RFC.`5322`.DateTime(
            year: year,
            month: month,
            day: day,
            hour: time.hour,
            minute: time.minute,
            second: isLeapSecond ? 59 : time.second,
            timezoneOffsetSeconds: 0
        )
        return isLeapSecond ? try moment.addingSeconds(1) : moment
    } catch {
        return nil
    }
}

private func isHTTPDateSpace(_ character: Character) -> Bool {
    character == " " || character == "\t"
}
