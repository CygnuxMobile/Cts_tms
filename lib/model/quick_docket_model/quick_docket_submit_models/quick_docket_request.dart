import 'dart:convert';

QuickDocketSubmitRequest quickDocketSubmitRequestFromJson(String str) =>
    QuickDocketSubmitRequest.fromJson(json.decode(str));

String quickDocketRequestToJson(QuickDocketSubmitRequest data) => json.encode(data.toJson());

class QuickDocketSubmitRequest {
  final String dockdt;
  final String partYCode;
  final String partyName;
  final String orgncd;
  final String paybas;
  final String currFinYear;
  final String baseCompanyCode;
  final String destcd;
  final int pkgsno;
  final int actuwt;
  final String invno;
  final String dockno;
  final String trnMOD;
  final String eWayBillNo;
  final String baseUserName;
  final String csgn;
  final String csge;
  final String toCity;

  QuickDocketSubmitRequest({
    required this.dockdt,
    required this.partYCode,
    required this.partyName,
    required this.orgncd,
    required this.paybas,
    required this.currFinYear,
    required this.baseCompanyCode,
    required this.destcd,
    required this.pkgsno,
    required this.actuwt,
    required this.invno,
    required this.dockno,
    required this.trnMOD,
    required this.eWayBillNo,
    required this.baseUserName,
    required this.csgn,
    required this.csge,
    required this.toCity,
  });

  factory QuickDocketSubmitRequest.fromJson(Map<String, dynamic> json) => QuickDocketSubmitRequest(
        dockdt: json["dockdt"],
        partYCode: json["partY_CODE"],
        partyName: json["party_name"],
        orgncd: json["orgncd"],
        paybas: json["paybas"],
        currFinYear: json["currFinYear"],
        baseCompanyCode: json["baseCompanyCode"],
        destcd: json["destcd"],
        pkgsno: json["pkgsno"],
        actuwt: json["actuwt"],
        invno: json["invno"],
        dockno: json["dockno"],
        eWayBillNo: json["eWayBillNo"],
        baseUserName: json["baseUserName"],
        trnMOD: json["trN_MOD"],
        csge: json['csge'],
        csgn: json["csgn"],
        toCity: json['toCity'],
      );

  Map<String, dynamic> toJson() => {
        "dockdt": dockdt,
        "partY_CODE": partYCode,
        "party_name": partyName,
        "orgncd": orgncd,
        "paybas": paybas,
        "currFinYear": currFinYear,
        "baseCompanyCode": baseCompanyCode,
        "destcd": destcd,
        "pkgsno": pkgsno,
        "actuwt": actuwt,
        "invno": invno,
        "dockno": dockno,
        "trN_MOD": trnMOD,
        "eWayBillNo": eWayBillNo,
        "baseUserName": baseUserName,
        "csge": csge,
        "csgn": csgn,
        "toCity": toCity,
      };
}
