import React, { useState, useRef } from 'react';
import { View, Text, StyleSheet, FlatList, Animated, TouchableOpacity, Image, Dimensions, ImageBackground } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { useAppContext } from '../context/AppContext';

const { width, height } = Dimensions.get('window');

const DATA = [
  { 
    id: '1', 
    title: 'Trái cây tươi sạch!', 
    desc: 'Cung cấp các loại trái cây nội địa và nhập khẩu tươi sạch, an toàn 100% cho sức khỏe.', 
    img: require('../../assets/onboarding1.png'),
  },
  { 
    id: '2', 
    title: 'Tuyển chọn kỹ lưỡng', 
    desc: 'Trái cây được chọn lựa từng quả từ nhà vườn uy tín, đảm bảo giữ nguyên hương vị tự nhiên.', 
    img: require('../../assets/onboarding2.png'),
  },
  { 
    id: '3', 
    title: 'Giao hàng siêu tốc', 
    desc: 'Đặt hàng nhanh chóng, đóng gói cẩn thận và giao tận tay bạn vẫn giữ trọn vẹn độ tươi ngon.', 
    img: require('../../assets/onboarding3.png'),
  },
];

export default function OnboardingScreen() {
  const [currentIndex, setCurrentIndex] = useState(0);
  const scrollX = useRef(new Animated.Value(0)).current;
  const slidesRef = useRef(null);
  const { completeOnboarding } = useAppContext();

  const handleDone = async () => {
    await completeOnboarding();
  };

  const renderItem = ({ item, index }) => {
    return (
      <View style={styles.slide}>
        {/* Khối decor mờ ảo phía sau */}
        <View style={[styles.decorBox, { transform: [{ rotate: index % 2 === 0 ? '-15deg' : '15deg' }] }]} />

        <View style={styles.imageContainer}>
          <Image 
            source={item.img} 
            style={styles.image} 
            resizeMode="contain" 
          />
        </View>

        <View style={styles.contentCard}>
          {/* Indicator */}
          <View style={styles.indicatorContainer}>
            {DATA.map((_, i) => {
              const dotWidth = scrollX.interpolate({
                inputRange: [(i - 1) * width, i * width, (i + 1) * width],
                outputRange: [8, 20, 8],
                extrapolate: 'clamp'
              });
              return (
                <Animated.View 
                  key={i} 
                  style={[
                    styles.dot, 
                    { 
                      width: dotWidth, 
                      backgroundColor: currentIndex === i ? '#C46312' : '#E5C2A3',
                      opacity: currentIndex === i ? 1 : 0.5 
                    }
                  ]} 
                />
              );
            })}
          </View>

          <Text style={styles.title}>{item.title}</Text>
          <Text style={styles.desc}>{item.desc}</Text>

          <TouchableOpacity 
            activeOpacity={0.8}
            onPress={currentIndex === DATA.length - 1 ? handleDone : () => slidesRef.current.scrollToIndex({ index: currentIndex + 1 })}
            style={styles.buttonWrapper}
          >
            <LinearGradient 
              colors={['#C46312', '#FF9C66']} 
              start={{x: 0, y: 0}} 
              end={{x: 1, y: 0}} 
              style={styles.btn}
            >
              <Text style={styles.btnText}>
                {currentIndex === DATA.length - 1 ? "Bắt đầu ngay →" : "Tiếp theo →"}
              </Text>
            </LinearGradient>
          </TouchableOpacity>
        </View>
      </View>
    );
  };

  return (
    <ImageBackground 
      source={require('../../assets/splash_bg.png')} 
      style={styles.container}
      resizeMode="cover"
    >
      <View style={styles.blurOverlay} />
      
      <FlatList
        data={DATA}
        renderItem={renderItem}
        horizontal
        pagingEnabled
        showsHorizontalScrollIndicator={false}
        onScroll={Animated.event([{ nativeEvent: { contentOffset: { x: scrollX } } }], { useNativeDriver: false })}
        onMomentumScrollEnd={(e) => setCurrentIndex(Math.round(e.nativeEvent.contentOffset.x / width))}
        ref={slidesRef}
        style={{ flex: 1 }}
      />
    </ImageBackground>
  );
}

const styles = StyleSheet.create({
  container: { 
    flex: 1, 
    backgroundColor: '#FFF5F0' 
  },
  blurOverlay: {
    position: 'absolute',
    width: width,
    height: height,
    backgroundColor: 'rgba(255, 255, 255, 0.45)', 
  },
  slide: { 
    width, 
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingTop: height * 0.08,
    paddingBottom: height * 0.06,
    height: '100%',
  },
  decorBox: {
    position: 'absolute',
    top: height * 0.12,
    width: width * 0.7,
    height: width * 0.7,
    backgroundColor: 'rgba(253, 225, 211, 0.5)',
    borderRadius: 50,
    zIndex: -1,
  },
  imageContainer: {
    width: width * 0.8,
    height: height * 0.38,
    borderRadius: 36,
    overflow: 'hidden',
    backgroundColor: '#FFFFFF',
    alignItems: 'center',
    justifyContent: 'center',
    elevation: 8,
    shadowColor: '#A65215',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.12,
    shadowRadius: 16,
  },
  image: {
    width: '85%',
    height: '85%',
  },
  contentCard: {
    width: width * 0.88,
    backgroundColor: '#FFFFFF',
    borderRadius: 36,
    paddingHorizontal: 24,
    paddingVertical: 28,
    alignItems: 'center',
    elevation: 10,
    shadowColor: '#A65215',
    shadowOffset: { width: 0, height: 8 },
    shadowOpacity: 0.15,
    shadowRadius: 20,
  },
  title: { 
    fontSize: 24, 
    fontWeight: '900', 
    color: '#402008', 
    textAlign: 'center' 
  },
  desc: { 
    fontSize: 14, 
    color: '#706055', 
    textAlign: 'center', 
    marginTop: 12, 
    lineHeight: 22,
    fontWeight: '600'
  },
  indicatorContainer: { 
    flexDirection: 'row', 
    marginBottom: 20 
  },
  dot: { 
    height: 8, 
    borderRadius: 4, 
    marginHorizontal: 4 
  },
  buttonWrapper: {
    width: '100%',
    marginTop: 24,
  },
  btn: { 
    width: '100%',
    height: 52, 
    borderRadius: 26, 
    alignItems: 'center', 
    justifyContent: 'center',
    shadowColor: '#C46312',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2,
    shadowRadius: 8,
    elevation: 4,
  },
  btnText: { 
    color: 'white', 
    fontWeight: '900', 
    fontSize: 16 
  }
});
