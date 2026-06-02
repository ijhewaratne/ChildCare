// /lib/screens/sharing_screen.dart
// Agent C: Wi-Fi Direct / Bluetooth sharing between devices.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/sharing_provider.dart';
import '../services/sharing_service.dart';
import '../utils/constants.dart';

class SharingScreen extends StatelessWidget {
  const SharingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final provider = context.watch<SharingProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(Tr.share(lang)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildContent(context, lang, provider),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String lang, SharingProvider provider) {
    switch (provider.state) {
      case SharingState.idle:
        return _buildModeSelection(context, lang);
      case SharingState.creatingGroup:
      case SharingState.connecting:
        return _buildLoading(provider.statusMessage ?? 'Connecting...');
      case SharingState.waitingForReceiver:
        return _buildWaitingForReceiver(context, lang);
      case SharingState.packaging:
      case SharingState.transferring:
        return _buildTransferring(provider);
      case SharingState.receiving:
        return _buildReceiving(provider);
      case SharingState.completed:
        return _buildCompleted(context, lang);
      case SharingState.error:
        return _buildError(context, lang, provider);
      default:
        return _buildModeSelection(context, lang);
    }
  }

  Widget _buildModeSelection(BuildContext context, String lang) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.devices, size: 64, color: AppColors.primary),
        const SizedBox(height: 24),
        Text(
          'Share Profile',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Transfer your child\'s profile and recordings to another device without internet.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        ElevatedButton.icon(
          onPressed: () => context.read<SharingProvider>().createGroup(),
          icon: const Icon(Icons.upload),
          label: const Text('Send Profile', style: TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => context.read<SharingProvider>().receivePackage(),
          icon: const Icon(Icons.download),
          label: const Text('Receive Profile', style: TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            minimumSize: const Size(double.infinity, 64),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }

  Widget _buildWaitingForReceiver(BuildContext context, String lang) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // QR Code placeholder.
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.textSecondary.withOpacity(0.3)),
            ),
            child: const Icon(Icons.qr_code, size: 120, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          Text(
            'Show this QR code to the other device',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.read<SharingProvider>().sendProfile(),
            child: const Text('Start Transfer'),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferring(SharingProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(value: provider.progress),
          const SizedBox(height: 16),
          Text(provider.statusMessage ?? 'Transferring...'),
        ],
      ),
    );
  }

  Widget _buildReceiving(SharingProvider provider) {
    return _buildLoading('Receiving data...');
  }

  Widget _buildCompleted(BuildContext context, String lang) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 64, color: AppColors.success),
          const SizedBox(height: 16),
          Text(
            'Transfer Complete!',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<SharingProvider>().reset();
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String lang, SharingProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            provider.error ?? 'Something went wrong',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.read<SharingProvider>().reset(),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
