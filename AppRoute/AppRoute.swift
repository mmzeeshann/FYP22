import Foundation

enum AppRoute: Hashable {
    case student(userId: Int, regNo: String, email: String?)
    case company(userId: Int, companyId: Int, email: String?)
    case ad(userId: Int, adId: Int, email: String?)
    case admin
}
//enum AppRoute {
//    case student(userId: Int, regNo: String, email: String)
//    case company(userId: Int, companyId: Int, email: String)
//    case ad(userId: Int, adId: Int, email: String)
//    case admin
//}
