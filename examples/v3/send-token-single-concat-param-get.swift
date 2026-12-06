// SendTokenSingleConcatParam با GET - مقدارهای قالب در رشته p داخل نشانی.
// مقدارها به ترتیب جای‌گاه قالب و با جداکننده ; در رشته p قرار می‌گیرند.
//
// برای آزمایش دستی مناسب است، برای محیط عملیاتی نه: در GET هم کلید حساب و هم
// مقدار رمز یک‌بارمصرف داخل نشانی می‌نشینند و در لاگ وب‌سرور و هدر Referer
// ثبت می‌شوند. واریانت POST را بردارید.
//
// جز Foundation به چیزی وابسته نیست. کپی کنید و در پروژه خودتان اجرا کنید.
//
//   PAYAM_RESAN_API_KEY=... swift examples/v3/send-token-single-concat-param-get.swift

// docs:start
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let apiKey = ProcessInfo.processInfo.environment["PAYAM_RESAN_API_KEY"] ?? ""

do {
    var components = URLComponents(
        string: "https://www.payam-resan.com/api/V3/SendTokenSingleConcatParam")!
    components.queryItems = [
        URLQueryItem(name: "ApiKey", value: apiKey),
        URLQueryItem(name: "TemplateKey", value: "postcode"),
        URLQueryItem(name: "Destination", value: "9121112222"),
        URLQueryItem(name: "p", value: "BARCODE-AAA;شیراز"),
    ]

    var request = URLRequest(url: components.url!)
    request.setValue("fsc-swift", forHTTPHeaderField: "source-app")
    request.timeoutInterval = 30

    let (data, httpResponse) = try await URLSession.shared.data(for: request)
    guard let http = httpResponse as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
        let status = (httpResponse as? HTTPURLResponse)?.statusCode ?? 0
        FileHandle.standardError.write(Data("خطای HTTP: \(status)\n".utf8))
        exit(1)
    }
    let response = try JSONSerialization.jsonObject(with: data) as? [String: Any]

    guard let success = response?["Success"] as? Bool, success else {
        let code = response?["ErrorCode"] as? Int ?? 0
        let message = response?["Error"] as? String ?? ""
        FileHandle.standardError.write(Data("ناموفق. کد \(code): \(message)\n".utf8))
        exit(1)
    }

    for message in response?["Result"] as? [[String: Any]] ?? [] {
        print("شناسه \(message["Id"] ?? 0)، متن نهایی: \(message["FinalText"] as? String ?? "")")
    }
} catch {
    FileHandle.standardError.write(Data("درخواست ناتمام ماند: \(error)\n".utf8))
    exit(1)
}
// docs:end
