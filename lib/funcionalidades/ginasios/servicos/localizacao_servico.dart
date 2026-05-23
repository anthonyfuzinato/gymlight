import 'package:geolocator/geolocator.dart';

class LocalizacaoServico {
  Future<Position> obterLocalizacaoAtual() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();

    if (!servicoAtivo) {
      throw Exception('Ativa a localização do dispositivo.');
    }

    var permissao = await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied) {
      throw Exception('Permissão de localização recusada.');
    }

    if (permissao == LocationPermission.deniedForever) {
      throw Exception(
        'Permissão bloqueada. Ativa a localização nas definições do telemóvel.',
      );
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}