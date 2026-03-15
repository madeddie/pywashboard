#!/usr/bin/env bash

# auth and URL retrieved from app
auth="ubix:u6ix1234"
initial_api_url="https://washboard.kiosoft.com:7005/api/vendors"
app_version="2.28.1"

CMD="curl -s -u ${auth}"

# TODO this should be input arg and/or config file
srcode=""${SRCODE}
username="${LOGIN}"
password="${PASSWORD}"
room_number="$1"

# retrieve vendor id using site registrastion code
vendor_id=$($CMD "${initial_api_url}/get_vendor_via_srcode?srcode=${srcode}" | jq -r '.vendor_id')

# retrieve vendor washboard URLs
washboard_url=$($CMD "${initial_api_url}/get_washboard_urls?vendor_id=${vendor_id}" | jq -r '.washboard_url')

# retrieve washboard API_KEY
washboard_api_key=$($CMD "${initial_api_url}/get_washboard_api_key?vendor_id=${vendor_id}" | jq -r '.washboard_api_key')

# retrieve location information
location_id=$(curl -s "${washboard_url}/api/locations/get_location_via_srcode?srcode=${srcode}&language=en" -H "X-API-KEY: ${washboard_api_key}" | jq -r '.location.location_id')

# login to washboard
user_token=$(curl -s -X POST "${washboard_url}/api/auth/login" -H "X-API-KEY: ${washboard_api_key}" -H "Content-Type: application/json" -d "{\"password\":\"${password}\",\"app_version\":\"${app_version}\",\"language\":\"1\",\"login\":\"${username}\"}" | jq -r '.token')

# retrieve room status
curl -s "${washboard_url}/api/rooms/room_status?location_id=${location_id}&room_number=${room_number}&token=${user_token}" -H "X-API-KEY: ${washboard_api_key}" -H "Cache-Control: no-cache"
