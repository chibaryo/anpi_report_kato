import 'dart:convert';
import 'dart:io';

import 'package:anpi_report_flutter/entity/userattr/joblevel.dart';
import 'package:anpi_report_flutter/entity/userattr/office_location.dart';
import 'package:anpi_report_flutter/providers/firestore/firestoreuser/firestoreuser_notifier.dart';
import 'package:anpi_report_flutter/providers/firestore/profile/profile_notifier.dart';
import 'package:anpi_report_flutter/router/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:custom_text_form_field_plus/custom_text_form_field_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import '../../config/app_env.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:anpi_report_flutter/repository/local/secure_storage_options.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../entity/userattr/department.dart';
import '../../models/deviceinfo.dart';
import '../../models/firestoreuser.dart';
import '../../models/profile.dart';
import '../../providers/api/account_api_cache.dart';
import '../../providers/api/me_api_repository_provider.dart';
import '../../providers/appStatus/isAlreadyQRAuthenticated.dart';
import '../../providers/firestore/deviceinfo/deviceinfo_notifier.dart';
import '../../providers/qrtext/qrtext_notifier.dart';
import '../../repository/betterauth/session_repository.dart';
import '../../repository/firebase/authrepo.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
//import 'package:dropdown_button2/dropdown_button2.dart';

@RoutePage()
class SignupScreen extends HookConsumerWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const storage = FlutterSecureStorage(aOptions: kSecureStorageAndroidOptions);
    final formKey = useMemoized(() => GlobalKey<FormBuilderState>());
    final AuthService authService = AuthService();
    final neonEnabled = SessionRepository.isNeonDataEnabled;
    final meApi = ref.watch(meApiRepositoryProvider);
    final sessionRepository = SessionRepository();

    final tFieldCompanyCodeController = useTextEditingController();
    final String targetCompanyCode = AppEnv.current.companyAuthCode;
    // Provider
    final qrTextProvider = ref.watch(qrTextNotifierProvider);
    final isAlreadyQRAuthed = ref.watch(isAlreadyQRAuthenticatedNotifierProvider);
    // bio
    final authorized = useState<String>('未認証');
    final userHistory = useState<List<Map<String, dynamic>>>([]);
    final LocalAuthentication auth = LocalAuthentication();


    final isValidCompanyCode = useListenableSelector(
      tFieldCompanyCodeController,
      () => tFieldCompanyCodeController.text == targetCompanyCode
    );

    final userNotifier = neonEnabled
        ? null
        : ref.watch(streamUserNotifierProvider.notifier);
    final deviceInfoNotifier = neonEnabled
        ? null
        : ref.watch(streamDeviceInfoNotifierProvider.notifier);
    final profileNotifier = neonEnabled
        ? null
        : ref.watch(streamProfileNotifierProvider.notifier);
    //
    final tFieldUserNameController = useTextEditingController();
/*    const targetCompanyCode = "C1040090==";
    final tFieldCompanyCodeController = useTextEditingController();
    final isValidCompanyCode = useListenableSelector(
      tFieldCompanyCodeController,
      () => tFieldCompanyCodeController.text == targetCompanyCode
    );
*/ 

    // ChoiceChip
    final selectedDepartments = useState<int>(DepartmentType.undefined.sortNumber); // Initially "未設定"
    final selectedOffice = useState<int>(OfficeLocationStatusType.undefined.sortNumber);
    final selectedJobLevel = useState<int>(JobLevelStatusType.undefined.sortNumber);

    const departmentOptions = DepartmentType.values;
    final isUndefinedSelected = useState<bool>(true); // Tracks if "undefined" is selected

    useEffect(() {
      storage.read(key: 'isAlreadyQRAuthenticated').then((result) {
        debugPrint(" ##  isAlreadyQRAuthenticated result ### ${result.toString()}");
        if (result == "yes") {
          ref.read(isAlreadyQRAuthenticatedNotifierProvider.notifier).updateFlag(true);
        }
      });

      return null;
    }, const []);


    Future<void> authenticate() async {
      bool authenticated = false;
      try {
        authenticated = await auth.authenticate(
          localizedReason: '生体認証でログインしてください',
          persistAcrossBackgrounding: true,
          biometricOnly: true,
        );

        // if true
        if (authenticated) {
          // Check if securestorage have userHistory
          userHistory.value.clear();
          final userHistoryOnStorage = await storage.read(key: "userHistory");
          if (userHistoryOnStorage != null) {
            final List<dynamic> userHistoryDecoded =
                jsonDecode(userHistoryOnStorage);
            final List<Map<String, dynamic>> userHistoryList =
                userHistoryDecoded
                    .map((history) => history as Map<String, dynamic>)
                    .toList();

            debugPrint("userHistory on storage: ${userHistoryList.toString()}");
            userHistory.value.addAll(userHistoryList);
          }
        }
      } catch (e) {
        //
      }

      authorized.value = authenticated ? '認証成功' : '認証失敗';
    }

    void toggleDepartmentSelection(DepartmentType department) {
      final sortNumber = department.sortNumber;

      if (sortNumber == DepartmentType.undefined.sortNumber) {
        // Toggle "undefined" state
        if (isUndefinedSelected.value) {
          selectedDepartments.value = 0;
          isUndefinedSelected.value = false;
        } else {
          selectedDepartments.value = 0;
          isUndefinedSelected.value = true;
        }
      } else {
        if (selectedDepartments.value & sortNumber == sortNumber) {
          // If already selected, unselect it
          selectedDepartments.value &= ~sortNumber;
        } else {
          // If "undefined" is currently selected, remove it
          if (isUndefinedSelected.value) {
            selectedDepartments.value = 0;
            isUndefinedSelected.value = false;
          }
          // Add the department to selection
          selectedDepartments.value |= sortNumber;
        }
      }

      // Ensure "undefined" is selected if no other departments are selected
      if (selectedDepartments.value == 0) {
        isUndefinedSelected.value = true;
      }
    }

    // Adjust the initial state to only select '未設定' at the start
/*    useEffect(() {
      selectedDepartments.value = DepartmentType.undefined.sortNumber;
      return null;
    }, []); */

/*
    ref.listen(streamAuthNotifierProvider, (previous, next) {
      // Check the current route
      final currentRoute = context.router.current.name;

      if (currentRoute == SignupRoute.name) {
        if (next.asData?.value != null) {
          context.router.replace(const AppHomeRoute());
        } else {
          context.router.replace(const SigninRoute());
        }
      }
    });
*/

// Helper method to get options for DropdownButton
List<DropdownMenuItem<int>> getJobLevelDropdownItems() {
  return JobLevelStatusType.values
      .map((location) => DropdownMenuItem<int>(
            value: location.sortNumber,
            child: Text(location.displayName),
          ))
      .toList();
}

// Helper method to get options for DropdownButton
List<DropdownMenuItem<int>> getOfficeLocationDropdownItems() {
  return OfficeLocationStatusType.values
      .map((location) => DropdownMenuItem<int>(
            value: location.sortNumber,
            child: Text(location.displayName),
          ))
      .toList();
}

// Helper function to get a list of selected departments
List<String> getSelectedDepartments(int selectedSum) {
  // Get a list of selected departments
  List<String> selectedDepartments = DepartmentType.values
      .where((department) => (selectedSum & department.sortNumber) == department.sortNumber)
      .map((department) => department.displayName)
      .toList();

  // If selectedSum includes departments other than "undefined", return those departments
  if (selectedSum != 0 && selectedDepartments.isNotEmpty) {
    return selectedDepartments.where((name) => name != '未設定').toList();
  }

  // If only "undefined" is selected or no other departments are selected, return "undefined" only
  return selectedDepartments.isEmpty ? ['未設定'] : selectedDepartments;
}

  Widget buildJobLevelDropDown() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownButtonFormField<int>(
        value: selectedJobLevel.value,
        onChanged: (int? newValue) {
          if (newValue != null) {
            selectedJobLevel.value = newValue;
            debugPrint("selectedJobLevel.value: ${selectedJobLevel.value}");
          }
        },
        items: getJobLevelDropdownItems(),
        decoration: const InputDecoration(
          labelText: 'Select jobLevel',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget buildOfficeLocationDropDown() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownButtonFormField<int>(
        value: selectedOffice.value,
        onChanged: (int? newValue) {
          if (newValue != null) {
            selectedOffice.value = newValue;
            debugPrint("selectedOffice.value: ${selectedOffice.value}");
          }
        },
        items: getOfficeLocationDropdownItems(),
        decoration: const InputDecoration(
          labelText: 'Select Office Location',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

    Widget buildDepsChoiceChips() {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: departmentOptions.map((department) {
                  final isSelected = department.sortNumber == DepartmentType.undefined.sortNumber
                      ? isUndefinedSelected.value
                      : (selectedDepartments.value & department.sortNumber) == department.sortNumber;
        
                  return ChoiceChip(
                    label: Text(department.displayName),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      toggleDepartmentSelection(department);
                    },
                  );
                }).toList(),
          ),
      );
    }

    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text("Anpi"),
          backgroundColor: Colors.purple[300],
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FormBuilder(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton(
                      onPressed: () async {
                        if (context.mounted) {
                          context.router.push(const ScanQRRoute());
                        }
                      },
                      child: const Text("QRスキャンする"),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      (isValidCompanyCode || qrTextProvider == targetCompanyCode || isAlreadyQRAuthed)
                        ? "認証QRスキャンOK"
                        : "認証QRをスキャンしてください",
                      ),
                    //Text((!isValidCompanyCode) || (qrTextProvider != targetCompanyCode) ? "認証QRをスキャンしてください" : "認証QRスキャンOK"),
                  ),
                          FormBuilderTextField(
                            name: "companyCode",
                            controller: tFieldCompanyCodeController,
                            decoration: const InputDecoration(labelText: "企業コード"),
                            obscureText: false,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            enabled: qrTextProvider == targetCompanyCode || isAlreadyQRAuthed ? false : true,
                            validator: (value) {
                              if (qrTextProvider == targetCompanyCode || isAlreadyQRAuthed) {
                                return null;
                              }

                              if (value == null || value.isEmpty) {
                                return "企業コードを入力してください";
                              }
                              if (value.length < 8) {
                                return "企業コードは8文字以上である必要があります";
                              }
                              if (value != targetCompanyCode) {
                                return "企業コードが正しくありません";
                              }
                              return null;
                            },
/*                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                            ]), */
                            keyboardType: TextInputType.text,
                            textCapitalization: TextCapitalization.none,
                          ),

/*                          FormBuilderTextField(
                            name: "companyCode",
                            controller: tFieldCompanyCodeController,
                            decoration: const InputDecoration(labelText: "企業コード"),
                            obscureText: false,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "企業コードを入力してください";
                              }
                              if (value.length < 8) {
                                return "企業コードは8文字以上である必要があります";
                              }
                              if (value != "C1040090==") {
                                return "企業コードが正しくありません";
                              }
                              return null;
                            },
/*                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                            ]), */
                            keyboardType: TextInputType.text,
                            textCapitalization: TextCapitalization.none,
                          ), */
                          // Email
                          CustomTextFormField(
                            hintText: "名前",
                            controller: tFieldUserNameController,
                            autofocus: true,
                            padding: const EdgeInsets.all(8.0),
                            enabledBorder: const UnderlineInputBorder(),
                            autocorrect: false,
                            border: const UnderlineInputBorder(),
                            focusedBorder: const UnderlineInputBorder(),
                            validator: (String? value) => Validations.emptyValidation(value),
                          ),
                          FormBuilderTextField(
                            name: "email",
                            decoration: const InputDecoration(labelText: "メールアドレス"),
                            obscureText: false,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                            ]),
                            autocorrect: false,
                            keyboardType: TextInputType.emailAddress,
                            textCapitalization: TextCapitalization.none,
                          ),
                          FormBuilderTextField(
                            name: "password",
                            decoration: const InputDecoration(labelText: "パスワード"),
                            obscureText: true,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                              FormBuilderValidators.minLength(6),
                            ]),
                          ),
                          FormBuilderTextField(
                            name: "confirmPassword",
                            decoration: const InputDecoration(labelText: "パスワード（確認）"),
                            obscureText: true,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.required(),
                              FormBuilderValidators.minLength(6),
                              (value) {
                                return FormBuilderValidators.equal<String>(
                                  formKey.currentState?.instantValue["password"] ?? '',
                                  errorText: 'パスワードが一致しません')(value);
                              },
                            ]),
                          ),
                          buildDepsChoiceChips(),
                          const SizedBox(height: 16),
                          Text('Selected department sum (bitwise): ${selectedDepartments.value}'),
                          Text('Selected Departments: ${getSelectedDepartments(selectedDepartments.value).join(", ")}'),
                          buildOfficeLocationDropDown(),
                          buildJobLevelDropDown(),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo[300],
                                      foregroundColor: Colors.white,
                                    ),
                                    //!isValidCompanyCode ? null :
                                    onPressed: (isValidCompanyCode || qrTextProvider == targetCompanyCode || isAlreadyQRAuthed) ? () async {
                                      formKey.currentState?.saveAndValidate();
                                      //
                                      final displayName = tFieldUserNameController.text;
                                      //final displayName = formKey.currentState?.value["username"];
                                      final email = formKey.currentState!.value["email"];
                                      final password = formKey.currentState!.value["password"];

                                      try {
                                        final companyCode =
                                            qrTextProvider == targetCompanyCode ||
                                                    isAlreadyQRAuthed
                                                ? targetCompanyCode
                                                : (formKey.currentState
                                                        ?.value["companyCode"] ??
                                                    tFieldCompanyCodeController
                                                        .text);
                                        final userAttr = {
                                          "officeLocation": selectedOffice.value,
                                          "jobLevel": selectedJobLevel.value,
                                          "department": selectedDepartments.value,
                                          "subscription": 1,
                                        };

                                        if (neonEnabled) {
                                          await meApi.register(
                                            email: email,
                                            password: password,
                                            username: displayName,
                                            companyCode: companyCode,
                                            userAttr: userAttr,
                                          );
                                          await sessionRepository.signInWithEmail(
                                            email: email,
                                            password: password,
                                          );
                                          final fcmToken =
                                              await storage.read(key: 'fcmToken');
                                          var udid = 'unknown';
                                          try {
                                            final deviceInfo = DeviceInfoPlugin();
                                            if (Platform.isAndroid) {
                                              udid = (await deviceInfo.androidInfo).id;
                                            } else if (Platform.isIOS) {
                                              udid = (await deviceInfo.iosInfo)
                                                      .identifierForVendor ??
                                                  'unknown';
                                            }
                                          } catch (_) {}
                                          await sessionRepository.registerDevice(
                                            udid: udid,
                                            platform: Platform.isIOS ? 'ios' : 'android',
                                            fcmToken: fcmToken,
                                            topics: const ['notice_all'],
                                          );
                                          invalidateAccountApiProviders(ref);
                                        } else {
                                          final result =
                                              await authService.createAccountByEmail(
                                            email,
                                            password,
                                          );
                                          debugPrint("result: $result");

                                          String? fcmToken =
                                              await storage.read(key: 'fcmToken');

                                          final newUser = FirestoreUser(
                                            username: displayName,
                                            email: email,
                                            isOnline: true,
                                            lastActive: DateTime.now(),
                                            accoutStatus: 1,
                                            createdAt: DateTime.now(),
                                            updatedAt: DateTime.now(),
                                          );

                                          await userNotifier!.addUser(result!, newUser);

                                          userHistory.value.clear();
                                          final userHistoryOnStorage =
                                              await storage.read(key: "userHistory");
                                          if (userHistoryOnStorage != null) {
                                            final List<dynamic> userHistoryDecoded =
                                                jsonDecode(userHistoryOnStorage);
                                            final List<Map<String, dynamic>>
                                                userHistoryList =
                                                userHistoryDecoded
                                                    .map((history) => history
                                                        as Map<String, dynamic>)
                                                    .toList();

                                            userHistory.value
                                                .addAll(userHistoryList);
                                          }
                                          final Map<String, String>
                                              currentUserAccount = {
                                            "email": email,
                                          };
                                          userHistory.value
                                              .insert(0, currentUserAccount);

                                          List<Map<String, dynamic>>
                                              resultUserHistory;
                                          if (userHistory.value.length > 2) {
                                            resultUserHistory =
                                                userHistory.value.sublist(0, 2);
                                          } else {
                                            resultUserHistory = userHistory.value;
                                          }

                                          await storage.write(
                                            key: "userHistory",
                                            value: jsonEncode(resultUserHistory),
                                          );

                                          final newDeviceInfo = DeviceInfo(
                                            fcmTokens: {
                                              "token": fcmToken,
                                              "updatedAt": DateTime.now(),
                                            },
                                            createdAt: DateTime.now(),
                                            updatedAt: DateTime.now(),
                                          );
                                          await deviceInfoNotifier!
                                              .addDeviceInfo(result, newDeviceInfo);

                                          await authService.updateDisplayName(displayName);

                                          final newProfile = Profile(
                                            uid: result,
                                            avatarUrl: [],
                                            userAttr: userAttr,
                                            createdAt: DateTime.now(),
                                            updatedAt: DateTime.now(),
                                          );
                                          await profileNotifier!
                                              .addProfile(result, newProfile);
                                        }

                                        userHistory.value.clear();
                                        final userHistoryOnStorage =
                                            await storage.read(key: "userHistory");
                                        if (userHistoryOnStorage != null) {
                                          final List<dynamic> userHistoryDecoded =
                                              jsonDecode(userHistoryOnStorage);
                                          userHistory.value.addAll(
                                            userHistoryDecoded
                                                .map((h) => h as Map<String, dynamic>),
                                          );
                                        }
                                        userHistory.value.insert(0, {"email": email});
                                        final trimmed = userHistory.value.length > 2
                                            ? userHistory.value.sublist(0, 2)
                                            : userHistory.value;
                                        await storage.write(
                                          key: "userHistory",
                                          value: jsonEncode(trimmed),
                                        );
                                        await storage.write(
                                          key: "isAlreadyQRAuthenticated",
                                          value: "yes",
                                        );

                                        if (context.mounted) {
                                          context.router.replace(const TabsRouterRoute());
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(e.toString()))
                                          );
                                        }
                                      }

                                    } : null,
                                    child: const Text("アカウント作成"),
                                  ),
                                )
                              ],
                            ),
                          ),
                          const Text("アカウントを持っている方："),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      if (context.mounted) {
                                        context.router.push(const SigninRoute());
                                      }
                                    },
                                    child: const Text("サインイン")
                                    ),
                                )
                              ],
                            ),
                          )
                        ],
                      )
                    ),
                  )
                ],
              ),
            ),
          )
        )
    );
  }
}
