import 'package:anaser/page/formulaire.view.dart';
import 'package:anaser/utils/global.colors.dart';
import 'package:flutter/material.dart';

class ButtoncloseDay extends StatelessWidget {
  const ButtoncloseDay({Key? key }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        print('Login');
        Navigator.push(
            context,
            PageRouteBuilder(
                pageBuilder: (_, __, ___) => FormulaireView()
        )
        );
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

        child: const Text('Fermez ma caisse',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }


}