-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/shared/sh_social.lua
local Social = Aeris.Phone.Social or {}

Aeris.Phone.Social = Social

Social.ACTION = {
	PUSH = 0,
	HELLO = 1,
	FEED = 2,
	STORIES = 3,
	PROFILE = 4,
	POSTS = 5,
	POST = 6,
	COMMENTS = 7,
	NOTICES = 8,
	PEOPLE = 9,
	REPORTS = 10,
	PUBLISH = 11,
	STORY = 12,
	COMMENT = 13,
	LIKE = 14,
	FOLLOW = 15,
	FRIEND = 16,
	BLOCK = 17,
	EDIT = 18,
	DELETE = 19,
	REPORT = 20,
	DISMISS = 21,
}

Social.LINK = {
	FOLLOW = 1,
	REQUEST = 2,
	FRIEND = 3,
	BLOCK = 4,
}

Social.CONTENT = {
	POST = 1,
	COMMENT = 2,
	STORY = 3,
	PROFILE = 4,
}

Social.NOTICE = {
	LIKE = 1,
	COMMENT = 2,
	FOLLOW = 3,
	REQUEST = 4,
	ACCEPT = 5,
}

Social.PEOPLE = {
	SEARCH = 0,
	FRIENDS = 1,
	FOLLOWING = 2,
	FOLLOWERS = 3,
	REQUESTS = 4,
}

Social.ACTION_BITS = 5
Social.SERIAL_BITS = 16
Social.KIND_BITS = 3

