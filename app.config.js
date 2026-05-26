import 'dotenv/config'; // Nạp biến môi trường từ file .env

export default {
  "expo": {
    "name": "ManaFruit Shop",
    "slug": "mana-fruit-shop",
    "version": "1.0.0",
    "scheme": "fruitshop-mobile",
    "orientation": "portrait",
    "icon": "./assets/fruitshop-logo.png",
    "userInterfaceStyle": "light",
    "newArchEnabled": true,
    "splash": {
      "image": "./assets/fruitshop-logo.png",
      "resizeMode": "contain",
      "backgroundColor": "#ffffff"
    },
    
    "facebookAppId": process.env.FACEBOOK_APP_ID, 
    "facebookDisplayName": "ManaFruit Shop",
    "facebookScheme": `fb${process.env.FACEBOOK_APP_ID}`,
    
    "ios": {
      "supportsTablet": true,
      "bundleIdentifier": "com.vankhai.fruitshop"
    },
    "android": {
      "package": "com.vankhai.fruitshop",
      "adaptiveIcon": {
        "foregroundImage": "./assets/fruitshop-logo.png",
        "backgroundColor": "#ffffff"
      },
      "edgeToEdgeEnabled": true
    },
    "web": {
      "favicon": "./assets/fruitshop-logo.png"
    },
    "plugins": [
      "expo-web-browser"
    ]
  }
};
