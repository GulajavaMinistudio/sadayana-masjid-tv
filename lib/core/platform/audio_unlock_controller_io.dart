import 'audio_unlock_controller.dart'
    show
        AudioUnlockController,
        NotifierAudioUnlockController,
        WebAudioUnlockStatus;

AudioUnlockController createAudioUnlockController() {
  return NotifierAudioUnlockController(
    initialStatus: WebAudioUnlockStatus.notRequired,
  );
}
