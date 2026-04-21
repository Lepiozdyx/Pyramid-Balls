import SwiftData
import Foundation

@Model
class UserModel {
    var id = UUID()
    
    var name: String?
    var photo: Data?
    
    init(id: UUID = UUID(), name: String? = nil, photo: Data? = nil) {
        self.id = id
        self.name = name
        self.photo = photo
    }
}
