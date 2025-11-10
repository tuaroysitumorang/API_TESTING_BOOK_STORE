Feature: Delete User

  Background:
    * def path = '/Account/v1/User'
    * def pathGenerateToken = '/Account/v1/GenerateToken'

    # Create User
    Given url baseUrl
    And path path
    And header Content-Type = 'application/json'
    And request userPayload
    When method post
    Then status 201
    * print 'Request:', userPayload
    * print 'Response:', response
    * def userId = response.userID
    * def userNameToGenerateToken = response.username
    * def passwordToGenerateToken = userPayload.password

    # Generate Token
    Given path pathGenerateToken
    And header Content-Type = 'application/json'
    And request { userName: '#(userNameToGenerateToken)', password: '#(passwordToGenerateToken)'}
    When method post
    Then status 200
    * def token = response.token
    * print 'Generated Token:', token
  Scenario: Delete user with valid UserId
    * def headerss = { Authorization: '#("Bearer " + token)', 'Content-Type': 'application/json' }
    Given path path + '/' + userId
    And headers headerss
    When method delete
    * print 'Request:', requestBody
    * print 'Response:', response
    Then status 200
Scenario: Delete user without token
    # Delete User 
    Given path path + '/' + userId
    When method delete
    * print 'Request:', requestBody
    * print 'Response:', response
    Then status 401
    And match response == { code: '1200', message: 'User not authorized!' }
Scenario: Delete user with invalid user id
    # Delete User
    * def headerss = { Authorization: '#("Bearer " + token)', 'Content-Type': 'application/json' }
    Given path path + '/' + 'invalid-user-id'
    And headers headerss
    When method delete
    * print 'Request:', requestBody
    * print 'Response:', response
    Then status 200
    And match response == { code: '1207', message: 'User Id not correct!' }