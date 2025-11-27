import { useEffect, useState } from 'react';
import { Text, View, StyleSheet } from 'react-native';
import { RNRecorderPlayer } from 'react-native-recorder-player';

export default function App() {
  const recorderPlayer = new RNRecorderPlayer();
  const [recordingPath, setRecordingPath] = useState('');

  useEffect(() => {
    // 检查录音权限
    recorderPlayer.checkRecordPermission().then((status) => {
      console.log('Record Permission Status:', status);
      if (status !== 'granted') {
        recorderPlayer.requestRecordPermission().then((granted) => {
          console.log('Record Permission Granted:', granted);
        });
      }
    });

    // 监听播放状态
    const playbackSub = recorderPlayer.addPlaybackStatusListener((event) => {
      console.log('Playback Status:', event.status);
    });

    // 监听录音状态
    const recordSub = recorderPlayer.addRecordStatusListener((event) => {
      console.log('Record Status:', event.status);
      if (event.status === 'preparing') {
        console.log('正在准备录音...');
      } else if (event.status === 'error') {
        console.error('Record Error:', event.error);
        if (event.error === 'too_short') {
          console.log('录音时间太短，已自动丢弃');
        } else if (event.error === 'permission_denied') {
          console.log('没有录音权限，请在设置中开启');
        }
      } else if (event.status === 'stopped' && event.url) {
        console.log('Record Finished:', event.url);
        // 录音结束后自动播放
        recorderPlayer.setupPlay(event.url).then(() => {
          recorderPlayer.play();
        });
      }
    });

    try {
      recorderPlayer
        .setupBgm('app_bg_music.wav', true, true)
        .catch(console.error);
    } catch (error) {
      console.error(error);
    }

    return () => {
      playbackSub.remove();
      recordSub.remove();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <View style={styles.container}>
      <Text
        style={styles.btn}
        onPress={() => {
          recorderPlayer.playBgm().catch(console.error);
        }}
      >
        播放背景音乐
      </Text>
      <Text
        style={[styles.btn, styles.bg_origin_red]}
        onPress={() => {
          recorderPlayer.pauseBgm();
        }}
      >
        暂停背景音乐
      </Text>
      <Text
        style={[styles.btn, styles.bg_yellow]}
        onPress={() => {
          recorderPlayer
            .setupPlay(
              'https://yodeb-dev.oss-cn-shanghai.aliyuncs.com/audio.wav'
            )
            .catch(console.error);
        }}
      >
        初始化其他音频
      </Text>
      <Text
        style={[styles.btn, styles.bg_green]}
        onPress={() => {
          recorderPlayer.play().catch(console.error);
        }}
      >
        播放其他音频
      </Text>
      <Text
        style={styles.btn}
        onPress={() => {
          recorderPlayer.pause(true).catch(console.error);
        }}
      >
        暂停其他音频
      </Text>
      <Text
        style={[styles.btn, styles.bg_red_little]}
        onPress={async () => {
          await recorderPlayer
            .setCategory('playAndRecord', 'default', [])
            .catch(console.error);
          const path = await recorderPlayer.startRecord().catch(console.error);
          setRecordingPath(path ?? '');
        }}
      >
        开始录音
      </Text>
      <Text
        style={styles.btn}
        onPress={async () => {
          await recorderPlayer.stopRecord().catch(console.error);
          await recorderPlayer
            .setActive(false, true)
            .catch(console.error)
            .then(async () => {
              await recorderPlayer.pauseBgm().catch(console.error);
              recorderPlayer.playBgm().catch(console.error);
            });
        }}
      >
        停止录音
      </Text>
      {recordingPath ? <Text>录音文件路径: {recordingPath}</Text> : null}
      {recordingPath ? (
        <>
          <Text
            style={styles.btn}
            onPress={async () => {
              await recorderPlayer.setActive(false, true).catch(console.error);
              await recorderPlayer
                .setCategory('playback', 'default', [])
                .catch(console.error);
              await recorderPlayer.setActive(true, false).catch(console.error);
              await recorderPlayer
                .setupPlay(recordingPath)
                .catch(console.error);
              recorderPlayer.play().catch(console.error);
            }}
          >
            播放录音结果
          </Text>
          <Text
            style={styles.btn}
            onPress={async () => {
              recorderPlayer.pause(true).catch(console.error);
            }}
          >
            ⏸ 暂停播放录音结果
          </Text>
        </>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 12,
  },
  btn: {
    width: 200,
    textAlign: 'center',
    padding: 10,
    backgroundColor: '#ddd',
    borderRadius: 5,
  },
  bg_yellow: {
    backgroundColor: 'yellow',
  },
  bg_origin_red: {
    backgroundColor: '#eb971aff',
  },
  bg_green: {
    backgroundColor: 'green',
  },
  bg_red_little: {
    backgroundColor: '#f7353588',
  },
});
