

local nativefs = require("BLAST.libs.nativefs")
local FILE_WRITER={
	file=nil,
	root=""
}





function FILE_WRITER:set_directory(dir)
	local real_path=""
	if dir=="" then
		real_path=love.filesystem.getRealDirectory(dir)
	else
		real_path=dir
	end
	
	self.root=real_path:gsub("\\","/").."/"
	nativefs.setWorkingDirectory(self.root)
end

function FILE_WRITER:set_in_relation(_dir)
	local path=self.root.._dir
	nativefs.setWorkingDirectory(path)
end

function FILE_WRITER:init(dir)
	self:set_directory(dir or "")
end


local function FILE_WRITER_file_exists(file_name,type)
	return love.filesystem.getInfo(file_name,type)
end


function FILE_WRITER:open(file_name)
	
	self.file,err=nativefs.newFile(file_name)
	self.file:open("w")
	
	return self,err
end 

function FILE_WRITER:write(txt)
	self.file:write(txt)
end 

function FILE_WRITER:close()	
	self.file:close()
end 


local nativefs = require("nativefs")
local FILE_WRITER={
	file=nil,
	root=""
}
---adj ajsd 

function FILE_WRITER:set_directory(dir)
	local real_path=""
	if dir=="" then
		real_path=love.filesystem.getRealDirectory(dir)
	else
		real_path=dir
	end
	
	self.root=real_path:gsub("\\","/").."/"
	nativefs.setWorkingDirectory(self.root)
end

function FILE_WRITER:set_in_relation(_dir)
	local path=self.root.._dir
	nativefs.setWorkingDirectory(path)
end

function FILE_WRITER:init(dir)
	self:set_directory(dir or "")
end


local function FILE_WRITER_file_exists(file_name,type)
	return love.filesystem.getInfo(file_name,type)
end


function FILE_WRITER:open(file_name)
	
	self.file,err=nativefs.newFile(file_name)
	self.file:open("w")
	
	return self,err
end 

function FILE_WRITER:write(txt)
	self.file:write(txt)
end 

function FILE_WRITER:close()	
	self.file:close()
end 

return FILE_WRITER