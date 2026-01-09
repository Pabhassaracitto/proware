#include <jni.h>
#include <android/log.h>
#include <cstring>
#include <cstdlib>
#include "SuperpoweredAndroidAudioIO.h"
#include "Superpowered.h"
#include "SuperpoweredSimple.h"
#include "SuperpoweredAdvancedAudioPlayer.h"
#include "SuperpoweredTimeStretching.h"

#define LOG_TAG "ProToneNative"
#define LOGD(...) __android_log_print(ANDROID_LOG_DEBUG, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

// Global Audio Engine State
static SuperpoweredAndroidAudioIO *audioIO = nullptr;
static Superpowered::AdvancedAudioPlayer *player = nullptr;
static float *stereoBuffer = nullptr;
static float currentSpeed = 1.0f;
static int currentPitchShift = 0;
static bool isLooping = false;
static double loopStartMs = 0.0;
static double loopEndMs = 0.0;
static unsigned int samplerate = 48000;
static unsigned int buffersize = 512;

// Audio Processing Callback - CORE FUNCTION
static bool audioProcessing(void *clientdata, short int *audioIO, int numberOfFrames, int samplerate) {
    if (!player) {
        memset(audioIO, 0, (size_t)numberOfFrames * 4);
        return false;
    }

    // Convert output buffer to float
    float *outputBuffer = stereoBuffer;

    // Process audio through Superpowered player
    bool hasAudio = player->processStereo(outputBuffer, false, (unsigned int)numberOfFrames);

    // Handle A-B Loop Logic
    if (isLooping && loopEndMs > loopStartMs) {
        double currentMs = player->positionMs;
        if (currentMs >= loopEndMs) {
            player->seek(loopStartMs);
        }
    }

    // Convert float to int16
    if (hasAudio) {
        Superpowered::FloatToShortInt(outputBuffer, audioIO, (unsigned int)numberOfFrames);
    } else {
        memset(audioIO, 0, (size_t)numberOfFrames * 4);
    }

    return hasAudio;
}

extern "C" {

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_initAudio(JNIEnv *env, jobject thiz, jint sr, jint bs) {
samplerate = (unsigned int)sr;
buffersize = (unsigned int)bs;

// Initialize Superpowered
Superpowered::Initialize("ExampleLicenseKey-WillExpireAfter90Days", false, false);

// Allocate stereo buffer
stereoBuffer = (float *)malloc(sizeof(float) * buffersize * 2 + 128);

// Create Advanced Audio Player
player = new Superpowered::AdvancedAudioPlayer(samplerate, 0);
player->syncMode = Superpowered::AdvancedAudioPlayer::SyncMode_None;

// Create Audio I/O
audioIO = new SuperpoweredAndroidAudioIO(
        samplerate,
        buffersize,
        false,  // no input
        true,   // enable output
        audioProcessing,
        nullptr
);

LOGD("Audio initialized: SR=%d, BS=%d", samplerate, buffersize);
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_loadFile(JNIEnv *env, jobject thiz, jstring filePath) {
if (!player) return;

const char *path = env->GetStringUTFChars(filePath, nullptr);
player->open(path);
env->ReleaseStringUTFChars(filePath, path);

LOGD("File loaded: %s", path);
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_play(JNIEnv *env, jobject thiz) {
if (player) player->play();
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_pause(JNIEnv *env, jobject thiz) {
if (player) player->pause();
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_seek(JNIEnv *env, jobject thiz, jdouble positionMs) {
if (player) player->seek(positionMs);
}

JNIEXPORT jdouble JNICALL
        Java_com_protone_flutter_SuperpoweredBridge_getPositionMs(JNIEnv *env, jobject thiz) {
return player ? player->positionMs : 0.0;
}

JNIEXPORT jdouble JNICALL
        Java_com_protone_flutter_SuperpoweredBridge_getDurationMs(JNIEnv *env, jobject thiz) {
return player ? player->durationMs : 0.0;
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_setSpeed(JNIEnv *env, jobject thiz, jfloat speed) {
if (!player) return;
currentSpeed = speed;
player->playbackRate = speed;
LOGD("Speed set to: %.2f", speed);
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_setPitch(JNIEnv *env, jobject thiz, jint semitones) {
if (!player) return;
currentPitchShift = (int)semitones;
player->pitchShiftCents = semitones * 100;
LOGD("Pitch set to: %d semitones", semitones);
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_setLoop(JNIEnv *env, jobject thiz, jdouble startMs, jdouble endMs) {
isLooping = true;
loopStartMs = startMs;
loopEndMs = endMs;
LOGD("Loop set: %.2f - %.2f ms", startMs, endMs);
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_clearLoop(JNIEnv *env, jobject thiz) {
isLooping = false;
loopStartMs = 0.0;
loopEndMs = 0.0;
}

JNIEXPORT jboolean JNICALL
        Java_com_protone_flutter_SuperpoweredBridge_isPlaying(JNIEnv *env, jobject thiz) {
return player ? player->playing : false;
}

JNIEXPORT void JNICALL
Java_com_protone_flutter_SuperpoweredBridge_cleanup(JNIEnv *env, jobject thiz) {
if (audioIO) {
delete audioIO;
audioIO = nullptr;
}
if (player) {
delete player;
player = nullptr;
}
if (stereoBuffer) {
free(stereoBuffer);
stereoBuffer = nullptr;
}
}

} // extern "C"