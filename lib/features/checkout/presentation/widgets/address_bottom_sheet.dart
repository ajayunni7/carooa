import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class AddressBottomSheet extends StatefulWidget {
  final ValueChanged<String> onSubmit;

  const AddressBottomSheet({super.key, required this.onSubmit});

  @override
  State<AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends State<AddressBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();

  String? _selectedCountry;
  String? _selectedState;

  final List<String> countries = ['India', 'USA', 'UK'];
  final List<String> states = ['Kerala', 'Tamil Nadu', 'Maharashtra'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SizedBox(
            height: SizeConfig.height(650),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text("Shipping Address", style: AppTextStyles.medium),
                      SizedBox(width: SizeConfig.width(50)),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.width(15)),

                  _buildTextField("Name", _nameController),
                  _buildTextField(
                    "Phone",
                    _phoneController,
                    keyboardType: TextInputType.phone,
                  ),
                  _buildDropdown("Country", countries, _selectedCountry, (val) {
                    setState(() => _selectedCountry = val);
                  }),
                  _buildDropdown("State", states, _selectedState, (val) {
                    setState(() => _selectedState = val);
                  }),
                  Text('May be used to assist delivery'),
                  SizedBox(height: SizeConfig.width(10)),
                  Container(
                    width: SizeConfig.screenWidth,
                    height: SizeConfig.width(50),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 2.0),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Text(
                        'Use My Location',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ),
                  SizedBox(height: SizeConfig.width(10)),
                  _buildTextField("Address Line 1", _address1Controller),
                  _buildTextField("Address Line 2", _address2Controller),
                  _buildTextField("City", _cityController),
                  _buildTextField(
                    "Pincode",
                    _pinCodeController,
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField("Landmark", _landmarkController),

                  SizedBox(height: SizeConfig.width(15)),
                  SizedBox(
                    width: SizeConfig.width(200),
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final fullAddress =
                              "${_nameController.text}, ${_phoneController.text}, "
                              "${_address1Controller.text}, ${_address2Controller.text}, "
                              "${_cityController.text}, ${_pinCodeController.text}, "
                              "${_landmarkController.text}, $_selectedState, $_selectedCountry";

                          widget.onSubmit(fullAddress);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text("Confirm", style: AppTextStyles.csub),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelStyle: AppTextStyles.csubheading,
          labelText: label,
          border: InputBorder.none,
          fillColor: AppColors.white,
          filled: true,
        ),
        validator:
            (value) => value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelStyle: AppTextStyles.csubheading,
          labelText: label,
          border: InputBorder.none,
          filled: true,
          fillColor: AppColors.white,
        ),
        items:
            items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Select $label' : null,
      ),
    );
  }
}
