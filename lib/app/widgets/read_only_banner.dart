import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../router.dart';
import '../data/access_state.dart';
import '../data/auth_repository.dart';
import '../theme/app_theme.dart';

/// Bungkus seluruh aplikasi: saat mode hanya-lihat aktif, pita merah tampil
/// di atas semua layar (setara banner merah di layout web) dan layar di
/// bawahnya digeser supaya tidak tertutup.
class ReadOnlyGate extends StatelessWidget {
  final Widget child;
  const ReadOnlyGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AccessState.instance,
      builder: (context, _) {
        final show = AccessState.instance.readOnly && AuthRepository.instance.isLoggedIn;
        // Struktur widget selalu sama (hanya isi slot banner yang berubah) supaya
        // state Navigator di [child] tidak dibuat ulang saat mode berganti.
        return Column(
          children: [
            if (!show) const SizedBox.shrink() else AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: Material(
                color: AppColors.error,
                child: SafeArea(
                  bottom: false,
                  child: InkWell(
                    onTap: showReadOnlyPrompt,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        children: [
                          Icon(Icons.lock_clock_outlined, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Masa aktif habis · hanya bisa melihat data',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            'Perpanjang',
                            style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(context: context, removeTop: show, child: child),
            ),
          ],
        );
      },
    );
  }
}

bool _promptOpen = false;

/// Popup "Masa aktif berakhir" dengan ajakan perpanjang (setara popup web).
Future<void> showReadOnlyPrompt([String? message]) async {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx == null || _promptOpen) return;
  _promptOpen = true;
  final isAdmin = AuthRepository.instance.currentUser?.isAdmin ?? false;
  try {
    final renew = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.lock_clock_outlined, color: AppColors.error, size: 30),
        title: const Text('Masa aktif berakhir'),
        content: Text(
          '${message ?? AccessState.instance.message}'
          '${isAdmin ? '' : '\n\nHubungi admin perusahaan Anda untuk memperpanjang langganan.'}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Nanti')),
          if (isAdmin)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Perpanjang'),
            ),
        ],
      ),
    );
    if (renew == true) appRouter.push('/payment-history');
  } finally {
    _promptOpen = false;
  }
}
