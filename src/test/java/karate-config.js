function fn() {
  var config = {};

  // Base URL global
  config.baseUrl = 'https://demoqa.com';

  // Payload template untuk user
  config.userPayload = {
    userName: 'karateUser' + java.util.UUID.randomUUID(),
    password: 'Karate@1234'
  };

  return config;
}