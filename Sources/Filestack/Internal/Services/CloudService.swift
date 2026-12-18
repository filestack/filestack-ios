//
//  CloudService.swift
//  Filestack
//
//  Created by Ruben Nine on 10/24/17.
//  Copyright © 2017 Filestack. All rights reserved.
//

import FilestackSDK
import Foundation

class CloudService {
    let session = URLSession.filestackDefault
    let baseURL = Constants.cloudURL

    func folderListRequest(provider: CloudProvider,
                           path: String,
                           authCallbackURL: URL,
                           apiKey: String,
                           security: Security? = nil,
                           token: String? = nil,
                           pageToken: String? = nil) -> URLRequest {
        let url = baseURL.appendingPathComponent("folder/list")

        var params: [String: Any] = [
            "apikey": apiKey,
            "appurl": authCallbackURL.absoluteString,
            "flow": "mobile",
        ]

        if let token = token {
            params["token"] = token
        }

        var cloud: [String: Any] = ["path": path]

        if let pageToken = pageToken {
            cloud["next"] = pageToken
        }

        params["clouds"] = [provider.description: cloudParams(cloud, for: provider)]

        if let security = security {
            params["policy"] = security.encodedPolicy
            params["signature"] = security.signature
        }

        return session.jsonRequest(url, payload: params)
    }

    func storeRequest(provider: CloudProvider,
                      path: String,
                      apiKey: String,
                      security: Security? = nil,
                      token: String? = nil,
                      storeOptions: StorageOptions) -> URLRequest {
        let url = baseURL.appendingPathComponent("store/")

        var params: [String: Any] = [
            "apikey": apiKey,
            "flow": "mobile",
            "clouds": [
                provider.description: cloudParams(["path": path, "store": storeOptions.asDictionary()], for: provider),
            ],
        ]

        if let token = token {
            params["token"] = token
        }

        if let security = security {
            params["policy"] = security.encodedPolicy
            params["signature"] = security.signature
        }

        return session.jsonRequest(url, payload: params)
    }

    func prefetchRequest(apiKey: String) -> URLRequest {
        let url = baseURL.appendingPathComponent("prefetch")
        let params: [String: Any] = ["apikey": apiKey]

        return session.jsonRequest(url, payload: params)
    }

    func logoutRequest(provider: CloudProvider, apiKey: String, token: String) -> URLRequest {
        let url = baseURL.appendingPathComponent("auth/logout")

        let params: [String: Any] = [
            "apikey": apiKey,
            "token": token,
            "flow": "mobile",
            "clouds": [
                provider.description: [:],
            ],
        ]

        return session.jsonRequest(url, payload: params)
    }

    /// Google Drive has no Google Picker on mobile, so ask the API for the Filestack UI mode: it requests
    /// `drive.readonly` and returns folder contents instead of an empty list (FS-13835).
    private func cloudParams(_ params: [String: Any], for provider: CloudProvider) -> [String: Any] {
        guard provider == .googleDrive else { return params }

        var params = params
        params["google_drive_picker_ui"] = "filestack"

        return params
    }
}
