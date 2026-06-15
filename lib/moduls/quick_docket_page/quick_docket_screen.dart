import 'package:cts_tms/moduls/quick_docket_page/quick_docket_controller.dart';
import 'package:cts_tms/widgets/custom_dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:info_widget/info_widget.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../utils/pref.dart';
import '../../widgets/app_size.dart';
import '../../widgets/dashboard_widgets/custom_drawer.dart';
import '../../widgets/tms_button.dart';
import '../../widgets/tms_normaltext.dart';
import '../../widgets/tost.dart';

class QuickDocketScreen extends StatefulWidget {
  const QuickDocketScreen({super.key});

  @override
  State<QuickDocketScreen> createState() => _QuickDocketScreenState();
}

class _QuickDocketScreenState extends State<QuickDocketScreen> {
  final SizedBox _sizedBox = const SizedBox(height: 8);

  final SizedBox _sizedBox12 = const SizedBox(height: 12);

  late QuickDocketController quickDocketController;

  @override
  void initState() {
    super.initState();
    quickDocketController = Get.put(QuickDocketController());
    quickDocketController.cityListApi();
  }

  GlobalKey<FormState> originLocationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> destinationFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> cityFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> transitModeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> billingTypeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> consignorFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> consigneeFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> noOfPkgsFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> approxWeightFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> customerFromKey = GlobalKey<FormState>();
  GlobalKey<FormState> invoiceNoFromKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return LoaderOverlay(
      useDefaultLoading: false,
      overlayColor: Colors.black.withOpacity(0.3),
      child: WillPopScope(
        onWillPop: () async {
          quickDocketController.ctrlClear();
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Quick Docket', style: TextStyle(color: Colors.white)),
            centerTitle: true,
            backgroundColor: const Color(0xff232F34),
            elevation: 0,
            leading: IconButton(
              onPressed: () {
                Get.back();
                quickDocketController.ctrlClear();
              },
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: SizedBox(
                height: double.infinity,
                width: double.infinity,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sizedBox12,
                      Row(
                        children: [
                          Expanded(child: noOfPackageTextField()),
                          const SizedBox(width: 10),
                          Expanded(child: approxWeightTextField()),
                        ],
                      ),
                      _sizedBox12,
                      Padding(
                        padding: const EdgeInsets.only(right: 10, bottom: 10),
                        child: const TmsText(text: 'Origin Location', fontSize: 12),
                      ),
                      originLocationDropdown(context),
                      _sizedBox12,
                      Row(
                        children: [
                          const TmsText(text: 'To City', fontSize: 12),
                          Spacer(),
                          Obx(() {
                            return Checkbox(
                              value: quickDocketController.isFreeText.value,
                              onChanged: (value) {
                                setState(() {
                                  quickDocketController.isFreeText.value = value!;
                                });
                              },
                            );
                          }),
                          const Text('Multi Enter City', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      if (quickDocketController.isFreeText.value) ...{
                        destinationLocationDropdown(context),
                      } else ...{
                        Form(
                          key: destinationFromKey,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.grey, width: 1),
                            ),
                            padding: const EdgeInsets.only(left: 8),
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: TextFormField(
                                controller: quickDocketController.toCityController,
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[A-Z ]'))],
                                onChanged: (value) {
                                  quickDocketController.toCityController.text.trim();
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Enter to city',
                                  labelStyle: TextStyle(color: Colors.black),
                                  border: InputBorder.none,
                                ),
                                keyboardType: TextInputType.text,
                                textCapitalization: TextCapitalization.characters,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Enter to city';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ),
                        ),
                      },
                      _sizedBox,
                      const TmsText(text: 'Billing Party', fontSize: 12),
                      _sizedBox,
                      Obx(
                        () => InkWell(
                          onTap: () {
                            Get.bottomSheet(
                              Container(
                                height: MediaQuery.of(context).size.height / 2,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                                  ),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: TextField(
                                          decoration: InputDecoration(
                                            labelText: 'Search Billing Party',
                                            prefixIcon: Icon(Icons.search),
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                                          ),
                                          onChanged: (value) {
                                            if(value.isNotEmpty){
                                              quickDocketController.custListApi(search: value);
                                            }

                                          },
                                        ),
                                      ),
                                      Expanded(
                                        child: Obx(() {
                                          if (quickDocketController.isLoadingCustomer.value) {
                                            return const Center(child: CircularProgressIndicator());
                                          }
                                          return quickDocketController.customerList.isEmpty
                                              ? const Center(child: Text("Search Billing Party"))
                                              : ListView.builder(
                                                  itemCount: quickDocketController.customerList.length,
                                                  itemBuilder: (context, index) {
                                                    final item = quickDocketController.customerList[index];
                                                    final itemText = "${item.custcd}-${item.custnm}";
                                                    return ListTile(
                                                      title: Text(itemText),
                                                      onTap: () {
                                                        quickDocketController.consignorId = item.custcd;
                                                        quickDocketController.consignorName.value = item.custnm;
                                                        quickDocketController.selectCustomerBillingType.value = item.custcat;
                                                        Get.back();
                                                        final billingTypes = quickDocketController.selectCustomerBillingType.value.split(',');
                                                        if (billingTypes.length == 1) {
                                                          final singleType = billingTypes.first.trim();
                                                          final matchingPayBasis = quickDocketController.pyaBasList.firstWhere(
                                                            (e) => e.codeId == singleType,
                                                            orElse: () => quickDocketController.pyaBasList.first,
                                                          );
                                                          quickDocketController.billingSelectType(matchingPayBasis.codeDesc);
                                                          quickDocketController.selectBillingType.value = matchingPayBasis.codeDesc;
                                                        } else {
                                                          quickDocketController.billingSelectType('');
                                                          quickDocketController.selectBillingType.value = '';
                                                        }
                                                      },
                                                    );
                                                  },
                                                );
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              isScrollControlled: true,
                            );
                          },
                          child: Dropdown(
                            image: 'assets/images/dashboardimages/Get a Receipt.png'.obs,
                            height: 28.0.obs,
                            enabled: false.obs,
                            isSize: false,
                            text: 'Select Billing Party '.obs,
                            list: quickDocketController.customerList.map((element) => "${element.custcd}-${element.custnm}").toList(),
                            selectedItem: quickDocketController.consignorName.isEmpty ? null : quickDocketController.consignorName,
                            globalKey: customerFromKey,
                            validator: (value) {
                              if (value == null || value == '') {
                                return 'Please Select Billing Party ';
                              }
                              return null;
                            },
                            onChanged: (String? p1) {},
                          ),
                        ),
                      ),
                      _sizedBox,
                      const TmsText(text: 'Billing Type', fontSize: 12),
                      _sizedBox,
                      Obx(() {
                        List<String> allowedBillingTypes = [];
                        if (quickDocketController.selectCustomerBillingType.value.isNotEmpty) {
                          List<String> customerBillingTypeCodes = quickDocketController.selectCustomerBillingType.value
                              .split(',')
                              .map((e) => e.trim())
                              .toList();
                          allowedBillingTypes = quickDocketController.pyaBasList
                              .where((e) => customerBillingTypeCodes.contains(e.codeId))
                              .map((e) => e.codeDesc)
                              .toList();
                        } else {
                          allowedBillingTypes = quickDocketController.pyaBasList.map((e) => e.codeDesc).toList();
                        }
                        return Dropdown(
                          image: 'assets/images/dashboardimages/Billing Machine.png'.obs,
                          height: 30.0.obs,
                          enabled: quickDocketController.consignorName.value.isEmpty ? false.obs : true.obs,
                          isSize: false,
                          selectedItem: quickDocketController.selectBillingType.value.isEmpty ? null : quickDocketController.selectBillingType,
                          list: allowedBillingTypes,
                          onChanged: (value) {
                            quickDocketController.billingSelectType(value!);
                            quickDocketController.selectBillingType.value = value;
                            if (value == "Paid") {
                              quickDocketController.selectConsignor.value = quickDocketController.consignorName.value;
                              quickDocketController.selectConsignorId = quickDocketController.consignorId;
                              quickDocketController.selectConsignee.value = '';
                              quickDocketController.isConsignor.value = false;
                              quickDocketController.isConsignee.value = true;
                            } else if (value == "To Pay") {
                              quickDocketController.selectConsignor.value = '';
                              quickDocketController.selectConsignee.value = quickDocketController.consignorName.value;
                              quickDocketController.selectConsigneeId = quickDocketController.consignorId;
                              quickDocketController.isConsignor.value = true;
                              quickDocketController.isConsignee.value = false;
                            } else {
                              quickDocketController.selectConsignor.value = '';
                              quickDocketController.selectConsignee.value = '';
                              quickDocketController.isConsignor.value = true;
                              quickDocketController.isConsignee.value = true;
                            }
                          },
                          text: 'Select Billing Type '.obs,
                          globalKey: billingTypeFromKey,
                          validator: (value) {
                            if (value == null || value == '') {
                              return 'Please Select  Billing Type ';
                            }
                            return null;
                          },
                        );
                      }),
                      _sizedBox12,
                      Obx(() {
                        return Dropdown(
                          enabled: quickDocketController.isConsignor,
                          height: 25.0.obs,
                          isSize: false,
                          text: '  Select to Consignor '.obs,
                          list: quickDocketController.corConList.map((element) => '${element.custcd}-${element.custnm}').toList(),
                          selectedItem: quickDocketController.selectConsignor.isEmpty ? null : quickDocketController.selectConsignor,
                          onChanged: (value) async {
                            if (value != null) {
                              quickDocketController.selectConsignorId = value.split("-").first.trim();
                              quickDocketController.selectConsignor.value = value.split("-").last.trim();
                            }
                          },
                          globalKey: consignorFromKey,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please Select Consignor';
                            }
                            return null;
                          },
                        );
                      }),
                      _sizedBox12,
                      Obx(() {
                        return Dropdown(
                          enabled: quickDocketController.isConsignee,
                          height: 25.0.obs,
                          isSize: false,
                          text: '  Select to Consignee '.obs,
                          selectedItem: quickDocketController.selectConsignee.isEmpty ? null : quickDocketController.selectConsignee,
                          list: quickDocketController.corConList.map((element) => '${element.custcd}-${element.custnm}').toList(),
                          onChanged: (value) async {
                            quickDocketController.selectConsigneeId = value?.split("-").first.trim() ?? '';
                            quickDocketController.selectConsignee.value = value?.split("-").last.trim() ?? '';
                            if (value != null) {
                              if (quickDocketController.selectBillingType.value == 'TBB' &&
                                  quickDocketController.selectConsignor.value == value.split("-").last.trim()) {
                                TmsToast.msg('Consignor and Consignee cannot be same for TBB billing type.');
                              }
                            }
                          },
                          globalKey: consigneeFromKey,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please Select Consignee ';
                            }
                            return null;
                          },
                        );
                      }),
                      _sizedBox12,
                      docketNoTextField(),
                      _sizedBox12,
                      invoiceNoTextField(),
                      _sizedBox12,
                      eWayBillTextField(),
                      const SizedBox(height: 30),
                      TmsButton(
                        text: 'Submit',
                        size: Size(double.infinity, AppSize.size(context).height * 0.06),
                        onPressed: () {
                          if (quickDocketController.selectBillingType.value == 'TBB' &&
                              quickDocketController.selectConsignor.value == quickDocketController.selectConsignee.value) {
                            TmsToast.msg('Consignor and Consignee cannot be same for TBB billing type.');
                            return;
                          }

                          quickDocketController.checkFiledValue(
                            context: context,
                            noOfPkgsFromKey: noOfPkgsFromKey,
                            customerFromKey: customerFromKey,
                            approxWeightFromKey: approxWeightFromKey,
                            billingTypeFromKey: billingTypeFromKey,
                            cityFromKey: cityFromKey,
                            invoiceNoFromKey: invoiceNoFromKey,
                            originLocationFromKey: originLocationFromKey,
                            consignorFromKey: consignorFromKey,
                            consigneeFromKey: consigneeFromKey,
                            transitModeFromKey: transitModeFromKey,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  originLocationDropdown(context) {
    if (Pref().getBranchCode() == 'HQTR') {
      return Obx(
        () => Dropdown(
          height: 25.0.obs,
          image: "assets/images/dashboardimages/To.png".obs,
          enabled: true.obs,
          isSize: false,
          text: Pref().getBaseLocation().isEmpty ? '  Select Location '.obs : '  ${Pref().getBaseLocation()}'.obs,
          list: ctrl.location.map((element) => '${element.locCode} - ${element.locName}').toList(),
          onChanged: (value) async {
            await ctrl.getLocationCode(value!);
          },
          globalKey: originLocationFromKey,
          validator: (value) {
            if (Pref().getBaseLocation().isEmpty) {
              return 'Please Select Origin Location ';
            }
            return null;
          },
        ),
      );
    } else {
      return Dropdown(
        height: 25.0.obs,
        image: "assets/images/dashboardimages/To.png".obs,
        enabled: false.obs,
        isSize: false,
        boxDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          // color: const Color(0xFFE9ECEF),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        text: Pref().getBaseLocation().isEmpty ? '  Select Location '.obs : '  ${Pref().getBaseLocation()}'.obs,
        list: [Pref().getBranchCode()],
        onChanged: (String) {},
      );
    }
  }

  destinationLocationDropdown(context) {
    return Obx(
      () => Form(
        key: destinationFromKey,
        child: Dropdown(
          image: "assets/images/dashboardimages/Form.png".obs,
          enabled: true.obs,
          height: 25.0.obs,
          isSize: false,
          text: '  Select to city '.obs,
          list: quickDocketController.cityList.map((element) => '${element.location} - ${element.cityCode}').toList(),
          onChanged: (value) async {
            if (value != null) {
              quickDocketController.toCityController.text = value.split("-").first;
              quickDocketController.selectCityCode = int.parse(value.split("-").last);
            }
            print(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>${quickDocketController.selectCity}");
            print(">>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>${quickDocketController.selectCityCode}");
          },
          globalKey: cityFromKey,
          validator: (value) {
            if (Pref().getBaseLocation().isEmpty) {
              return 'Please Select to city ';
            }
            return null;
          },
        ),
      ),
    );
  }

  noOfPackageTextField() {
    return Form(
      key: noOfPkgsFromKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        padding: const EdgeInsets.only(left: 8),
        width: double.infinity,
        child: Row(
          children: [
            Image(image: AssetImage('assets/images/dashboardimages/Product.png'), height: 20),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextFormField(
                  autofocus: true,
                  focusNode: quickDocketController.noOfPkgsFocusNode,
                  controller: quickDocketController.noOfPackageController,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      int qty = int.parse(value);
                      if (qty < 0) {
                        quickDocketController.noOfPackageController.text = '0';
                      } else if (qty >= 1000) {
                        quickDocketController.noOfPackageController.text = '1000';
                      } else {
                        print(value);
                      }
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'No. of Package',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter No. of Package qty';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  invoiceNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          Image(image: AssetImage('assets/images/dashboardimages/Cheque.png'), height: 25),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Form(
                key: invoiceNoFromKey,
                child: TextFormField(
                  controller: quickDocketController.invoiceNoController,
                  decoration: const InputDecoration(
                    labelText: ' Invoice No ',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter Invoice Number';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  relivrInvoiceNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          Image(image: AssetImage('assets/images/dashboardimages/Cheque.png'), height: 25),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextFormField(
                controller: quickDocketController.invoiceNoController,
                decoration: const InputDecoration(
                  labelText: ' Invoice No ',
                  labelStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  docketNoTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          Image(image: AssetImage('assets/images/dashboardimages/Box.png'), height: 25),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextFormField(
                controller: quickDocketController.docketNoController,
                decoration: const InputDecoration(
                  labelText: ' Docket No ',
                  labelStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  eWayBillTextField() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey, width: 1),
      ),
      padding: const EdgeInsets.only(left: 12),
      width: double.infinity,
      child: Row(
        children: [
          Image(image: AssetImage('assets/images/dashboardimages/E Way Bill no.png'), height: 25),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: TextFormField(
                controller: quickDocketController.eWayBillNoController,
                decoration: const InputDecoration(
                  labelText: ' EWay Bill No ',
                  labelStyle: TextStyle(color: Colors.black),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  approxWeightTextField() {
    return Form(
      key: approxWeightFromKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey, width: 1),
        ),
        padding: const EdgeInsets.only(left: 8),
        width: double.infinity,
        child: Row(
          children: [
            Image(image: AssetImage('assets/images/dashboardimages/Scale.png'), height: 20),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TextFormField(
                  focusNode: quickDocketController.approxWeightFocusNode,
                  controller: quickDocketController.approxWeightController,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      num weight = num.parse(value);
                      if (weight < 0) {
                        quickDocketController.approxWeightController.text = '0.0';
                      }
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Approx Weight',
                    labelStyle: TextStyle(color: Colors.black),
                    border: InputBorder.none,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter Approx Weight';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InfoText() {
    return Row(
      children: [
        Image(image: AssetImage('assets/images/dashboardimages/Info.png'), height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: TmsText(
            textAlign: TextAlign.start,
            text: 'Please enter correct docket no. \nIf you don’t have docket no. system will auto generate it.',
            fontSize: 10,
            color: Color(0xff232F34),
          ),
        ),
      ],
    );
  }

  customInfo({required String text}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Image(image: AssetImage('assets/images/dashboardimages/Info.png'), height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: TmsText(textAlign: TextAlign.start, text: text, fontSize: 10, color: Color(0xff232F34)),
          ),
        ],
      ),
    );
  }
}
