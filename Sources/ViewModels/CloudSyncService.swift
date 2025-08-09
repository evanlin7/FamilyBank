import Foundation
import CloudKit

struct FamilyBankSnapshot: Codable {
    let members: [FamilyMember]
    let templates: [TaskTemplate]
    let updatedAt: Date
}

final class CloudSyncService {
    private let container: CKContainer?
    private let database: CKDatabase?
    private let recordID = CKRecord.ID(recordName: "FamilyBankSnapshot")
    private let recordType = "FamilyBankSnapshot"

    init() {
        if CloudSyncConfig.isEnabled {
            let c = CKContainer.default()
            self.container = c
            self.database = c.privateCloudDatabase
        } else {
            self.container = nil
            self.database = nil
        }
    }

    func accountStatus(completion: @escaping (CKAccountStatus) -> Void) {
        guard CloudSyncConfig.isEnabled, let container = container else { completion(.couldNotDetermine); return }
        container.accountStatus { status, _ in
            completion(status)
        }
    }

    func fetchSnapshot(completion: @escaping (Result<FamilyBankSnapshot?, Error>) -> Void) {
        guard CloudSyncConfig.isEnabled, let database = database else { completion(.success(nil)); return }
        accountStatus { status in
            guard status == .available else {
                completion(.success(nil))
                return
            }
            database.fetch(withRecordID: self.recordID) { record, error in
                if let ckError = error as? CKError, ckError.code == .unknownItem {
                    completion(.success(nil))
                    return
                }
                if let error = error { completion(.failure(error)); return }
                guard let record = record, let json = record["json"] as? String, let data = json.data(using: .utf8) else {
                    completion(.success(nil))
                    return
                }
                do {
                    let snapshot = try JSONDecoder().decode(FamilyBankSnapshot.self, from: data)
                    completion(.success(snapshot))
                } catch { completion(.failure(error)) }
            }
        }
    }

    func saveSnapshot(_ snapshot: FamilyBankSnapshot, completion: ((Result<Void, Error>) -> Void)? = nil) {
        guard CloudSyncConfig.isEnabled, let database = database else { completion?(.success(())); return }
        accountStatus { status in
            guard status == .available else {
                completion?(.success(()))
                return
            }
            let record = CKRecord(recordType: self.recordType, recordID: self.recordID)
            do {
                let data = try JSONEncoder().encode(snapshot)
                let json = String(data: data, encoding: .utf8) ?? "{}"
                record["json"] = json as CKRecordValue
                database.save(record) { _, error in
                    if let error = error { completion?(.failure(error)); return }
                    completion?(.success(()))
                }
            } catch {
                completion?(.failure(error))
            }
        }
    }
}


