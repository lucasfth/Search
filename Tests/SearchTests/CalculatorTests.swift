import XCTest
@testable import Search

final class CalculatorTests: XCTestCase {
    private func value(_ typed: String) -> String? { Calculator.answer(for: typed)?.value }

    func testASumWithItsEqualsSignIsWorkedOut() {
        XCTAssertEqual(Calculator.answer(for: "2+2=")?.line, "2+2 = 4")
        XCTAssertEqual(value("2 + 2 ="), "4")
        XCTAssertEqual(value("2+3*4="), "14", "times before plus")
        XCTAssertEqual(value("(2+3)*4="), "20")
        XCTAssertEqual(value("2^3^2="), "512", "powers run right to left")
        XCTAssertEqual(value("-3+5="), "2")
        XCTAssertEqual(value("0.1+0.2="), "0.3")
        XCTAssertEqual(value("7/2="), "3.5")
        XCTAssertEqual(value("6×7="), "42")
        XCTAssertEqual(value("10%3="), "1")
    }

    func testAnythingElseIsLeftToTheField() {
        XCTAssertNil(value("2+2"), "no equals sign, so it may be a search or an address")
        XCTAssertNil(value("="))
        XCTAssertNil(value("2020"))
        XCTAssertNil(value("1/0="), "dividing by nothing")
        XCTAssertNil(value("2+="))
        XCTAssertNil(value("(2+3="))
        XCTAssertNil(value("1.2.3+1="))
        XCTAssertNil(value("apple+2="))
        XCTAssertNil(value("example.com="))
    }
}
