import 'package:flutter/material.dart';
import 'package:yas_martix/core/common/widgets/images/circular_image.dart';
import 'package:yas_martix/core/helpers/helper_functions.dart';

class ProfilePicture extends StatelessWidget {
  final String image;

  const ProfilePicture({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          CircularImage(imageURL: image, width: 80, height: 80),
          TextButton(
            onPressed: () => YHelperFunctions.showSnackBar(
              context,
              "Changing the photo is coming in the next version",
            ),
            child: const Text("Change Profile Picture"),
          ),
        ],
      ),
    );
  }
}
