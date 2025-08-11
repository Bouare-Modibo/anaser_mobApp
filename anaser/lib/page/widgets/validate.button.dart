import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';



class ValidateButton extends StatelessWidget {
  const ValidateButton({Key? key }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        print('Login');
      },
      child: Container(

        alignment: Alignment.center,
        height: 50,
        decoration: BoxDecoration(
          color: GLobalColors.mainColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),

              blurRadius: 10,
            ),

          ],
        ),

        child: const Text('Valider',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }


}