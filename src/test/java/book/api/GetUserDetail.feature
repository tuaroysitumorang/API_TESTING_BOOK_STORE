Feature: Get Detail of User
  Background:
    * def path = '/Account/v1/User'
    * def pathBook = 'BookStore/v1/Books'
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

    * def headerss = { Authorization: '#("Bearer " + token)', 'Content-Type': 'application/json' }
Scenario: with valid user id
    Given path path + '/' + userId
    And headers headerss
    When method Get
    * print 'Response:', response
    Then status 200
    And match response ==
    """
    {
    userId: '#(userId)',
    username: '#(userNameToGenerateToken)',
    books: '#[]'
    }
    """

Scenario: with user already add the book
    # Ambil random ISBN sebelum semua scenario
    Given url baseUrl
    And path 'BookStore/v1/Books'
    When method get
    Then status 200
    * def books = response.books
    * def randomIndex = Math.floor(Math.random() * books.length)
    * def randomIsbn = books[randomIndex].isbn
    * print 'Random ISBN:', randomIsbn

    # add book
    * def headerss = { Authorization: '#("Bearer " + token)', 'Content-Type': 'application/json' }
    * def requestBody =
    """
    {
        "userId": '#(userId)',
        "collectionOfIsbns": [
            { "isbn": '#(randomIsbn)' }
        ]
    }
     """
    Given url baseUrl
    And path pathBook
    And headers headerss
    And request requestBody
    When method post
    * print 'Request:', requestBody
    * print 'Response:', response
    Then status 201

    # Get detail
    Given path path + '/' + userId
    And headers headerss
    When method Get
    * print 'Response:', response
    Then status 200
    And match response ==
     """
      {
        userId: "#string",
        username: "#string",
        books: [
            {
            isbn: "#string",
            title: "#string",
            subTitle: "#string",
            author: "#string",
            publish_date: "#string",
            publisher: "#string",
            pages: "#number",
            description: "#string",
            website: "#string"
            }
        ]
        }
    """
Scenario: with invalid user id
    Given path path + '/8264uiwe8763843hgeriu873' 
    And headers headerss
    When method Get
    * print 'Response:', response
    Then status 401
    And match response == { code: '1207', message: 'User not found!' }

Scenario: with empty token
    Given path path + '/' + userId
    When method Get
    * print 'Response:', response
    Then status 401
    And match response == { code: '1200', message: 'User not authorized!' }