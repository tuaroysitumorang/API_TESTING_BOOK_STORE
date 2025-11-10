Feature: Book Store

  Background:
    * def path = '/Account/v1/User'
    * def pathBook = 'BookStore/v1/Books'
    * def pathGenerateToken = '/Account/v1/GenerateToken'

    # Ambil random ISBN sebelum semua scenario
    Given url baseUrl
    And path 'BookStore/v1/Books'
    When method get
    Then status 200
    * def books = response.books
    * def randomIndex = Math.floor(Math.random() * books.length)
    * def randomIsbn = books[randomIndex].isbn
    * print 'Random ISBN:', randomIsbn

    # simpan expected response untuk add book
    * def expectedAddBookResponse =
    """
    {
      "books": [
        { "isbn": "#(randomIsbn)" }
      ]
    }
    """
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

  Scenario Outline: Add list book with <title>
    * def headerss = { Authorization: '#("Bearer " + token)', 'Content-Type': 'application/json' }
    * def requestBody =
    """
    {
        "userId": <userId>,
        "collectionOfIsbns": [
            { "isbn": <isbn> }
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
    Then status <status>
    And match response == <expectedResponse>

Examples:
  |title                  | userId                                               | isbn                       | status | expectedResponse                                                                   |
  |valid data             | '#(userId)'                                          |'#(randomIsbn)'             | 201    | expectedAddBookResponse                                                            |
  |user id is empty       | ''                                                   | '#(randomIsbn)'            | 401    | { code: '1207', message: 'User Id not correct!' }                                  |
  |user id is null        | null                                                 | '#(randomIsbn)'            | 401    | { code: '1207', message: 'User Id not correct!' }                                  |
  |invalid user id        | 'invalid-user-id'                                    | '#(randomIsbn)'            | 401    | { code: '1207', message: 'User Id not correct!' }                                  |
  |empty isbn             | '#(userId)'                                          | ''                         | 400    | { code: '1205', message: 'ISBN supplied is not available in Books Collection!' }   |
  |isbn is null           | '#(userId)'                                          | null                       | 400    | { code: '1205', message: 'ISBN supplied is not available in Books Collection!' }   |
  |invalid isbn           | '#(userId)'                                          | '38494279129873'           | 400    | { code: '1205', message: 'ISBN supplied is not available in Books Collection!' }   |

  Scenario: Add list book with existing data
    # Generate Token Existing user
    Given path pathGenerateToken
    And header Content-Type = 'application/json'
    And request { userName: 'yediroq2w2ej', password: 'Turoyeds223s@'}
    When method post
    Then status 200
    * def tokenExistingUser = response.token
    * print 'Generated Token:', tokenExistingUser

    # add list of book
    * def headerss = { Authorization: '#("Bearer " + tokenExistingUser)', 'Content-Type': 'application/json' }
    * def requestBody = 
    """
    {
       "userId": '6b5d05bc-1e7e-419b-905f-3e7e7b092c53',
       "collectionOfIsbns": [
         { "isbn": '9781449331818' }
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
    Then status 400
    And match response == { code: '1210', message: "ISBN already present in the User's Collection!" }
