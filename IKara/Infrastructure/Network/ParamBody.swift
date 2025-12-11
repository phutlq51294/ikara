//
//  ParamBody.swift
//  IKara
//
//  Created by Phien on 4/12/25.
//

/// Body encodable cho các API dùng tham số `parameters` đã mã hoá
struct ParametersBody: Encodable {
    let parameters: String
}
