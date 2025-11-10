Feature: Create New user

  Background:
    * def path = '/Account/v1/User'
  Scenario: create new user with valid username and password
    Given url baseUrl
    And path path
    And header Content-Type = 'application/json'
    And request userPayload
    When method post
    Then status 201
    * print 'Request:', userPayload
    * print 'Response:', response
    * def userId = response.userID
    * def userName = response.username
  Scenario Outline: create new user negative tests with <title>
    * def payload = { userName: <userName>, password: <password> }
    Given url baseUrl
    And path path
    And request payload
    When method post
    Then status <expectedStatus>
    * print 'Request:', payload
    * print 'Response:', response
    And match response == <expectedResponse>

    Examples:
      | title                            | userName         | password     | expectedStatus | expectedResponse | 
      | empty username, valid password   | ''               | Karate@1234  | 400            | { code: '1200', message: 'UserName and Password required.' } |
      | null username, valid password    | null             | Karate@1234  | 400            | { code: '1200', message: 'UserName and Password required.' } |
      | valid username, null password    | 'karateUserTest' | null         | 400            | { code: '1200', message: 'UserName and Password required.' } |
      | valid username, empty password   | 'karateUserTest' | ''           | 400            | { code: '1200', message: 'UserName and Password required.' } |
      | valid username, weak password    | 'karateUserTest' | 'weakpass'   | 400            | { code: '1300', message: 'Passwords must have at least one non alphanumeric character, one digit (\'0\'-\'9\'), one uppercase (\'A\'-\'Z\'), one lowercase (\'a\'-\'z\'), one special character and Password must be eight characters or longer.' } |