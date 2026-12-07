extends VBoxContainer

@onready var http: HTTPRequest = get_parent().get_node("HTTPRequest")

const datastorekey = "dKHrUo0ZT0WyzVzXq6xT9bXNqx3AC3bhsRR2T/DsA7k4bcjfZXlKaGJHY2lPaUpTVXpJMU5pSXNJbXRwWkNJNkluTnBaeTB5TURJeExUQTNMVEV6VkRFNE9qVXhPalE1V2lJc0luUjVjQ0k2SWtwWFZDSjkuZXlKaVlYTmxRWEJwUzJWNUlqb2laRXRJY2xWdk1GcFVNRmQ1ZWxaNldIRTJlRlE1WWxoT2NYZ3pRVU16WW1oelVsSXlWQzlFYzBFM2F6UmlZMnBtSWl3aWIzZHVaWEpKWkNJNklqTTROREUyTmpRNU9Ea2lMQ0poZFdRaU9pSlNiMkpzYjNoSmJuUmxjbTVoYkNJc0ltbHpjeUk2SWtOc2IzVmtRWFYwYUdWdWRHbGpZWFJwYjI1VFpYSjJhV05sSWl3aVpYaHdJam94TnpVek5qa3dPVFExTENKcFlYUWlPakUzTlRNMk9EY3pORFVzSW01aVppSTZNVGMxTXpZNE56TTBOWDAubmR1OXBfRS1aVF8yUDcwb212V1RMY3lYN052Y2UtY3gwZ21YeTJ4cVBPT1pLN2ZxZldHdnZKTFMxaHAzYmZrc3RLQWdockRBVUdUWW0zWThkeXl5OXJFbTRfckNfS2l1eEdqS3hRQTI2TmUwTlV2aThSYl8wWmNxWmZGcW9IT2Y5OE5LYkJpVFJDcEIzS21kS1NsNDZiMzVaemZRbmw0aVQ4ajRwem1WbWJjeW1EUG1rTVluWlFXSDdpaUQwMHJlakg0a1I0bEZfYWNVY25zNm10a1M0Q243djV2MXhnODRsZUhwS0JqaWRxaDVhYzF6c0hrWkJxaGdpUVdycDZCbS1UdFlpd0wyMDFHcGhEWXdsNXBzMlpEalJGcVYxSDhTeHdnMXd2TjEteE9BX2lHQ0dJYTl0NlFoZjJuc04xa1pleE5ma2g5TUJCNk5xeWJrLW1BZGln"
var chartlist = []

func _ready() -> void :
    http.request_completed.connect(_on_request_completed)
    updatelist()

func getChartlist():
    pass

func get_charts():
    var headers: PackedStringArray = [
        "x-api-key: " + datastorekey
        ]
    http.request("https://apis.roblox.com/cloud/v2/universes/6596003198/data-stores", headers)

func get_id():
    var headers: PackedStringArray = [
        "x-api-key: " + datastorekey
        ]
    http.request("https://apis.roblox.com/cloud/v2/universes/6596003198/data-stores/live/entries/3841664989", headers)
func updatelist():
    var headers: PackedStringArray = [
        "x-api-key: " + datastorekey, 
        "Content-Type: application/json"
        ]
    var chartlist = {
        songlist = [
            {
                "id": "test"
            }
        ]
    }
    var body = "{\n  \"etag\": \"string\",\n  \"value\": \"string\",\n  \"attributes\": {}\n}"




    http.request("https://apis.roblox.com/cloud/v2/universes/6596003198/data-stores/ChartersDen/entries?id=test123", headers, HTTPClient.Method.METHOD_POST, body)

var reqsuccess
var responsecode
var bodyresponse

func _on_request_completed(result, response_code, headers, body):
    var json = JSON.parse_string(body.get_string_from_utf8())
    bodyresponse = json
    responsecode = response_code
    reqsuccess = result == http.RESULT_SUCCESS
    print(result)
    print(response_code)
    print(json)
