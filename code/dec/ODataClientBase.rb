#!/usr/bin/env ruby

require 'rubygems'
require 'getoptlong'
require 'net/http'
require 'date'
require 'nokogiri'
require 'json'
require 'filesize'

require 'cuc/Log4rLoggerFactory'
require 'ctc/API_DHUS'
require 'dec/DEC_Environment'

module DEC

class ODataClientBase

   include CUC::DirUtils
   include DEC
   
   ## -------------------------------------------------------------
   
   def initialize(user, password, query, creationtime, datetime, sensingtime, full_path_dir, download, logger, list_only = false, debug = false)
      @user          = user
      @password      = password      
      @query         = query.upcase
      @creationtime  = creationtime
      @datetime      = datetime
      @sensingtime   = sensingtime
      @full_path_dir = full_path_dir
      @download      = download
      @logger        = logger
      @list_only     = list_only
      @format        = "json"
      @currentDate   = DateTime.now.strftime("%Y%m%dT%H%M%S")
      
      if debug == true then
         self.setDebugMode
      end

      if @sensingtime != nil then
         @sensingStart = @sensingtime.split(",")[0]
         @sensingEnd   = @sensingtime.split(",")[1]
      end

      if @creationtime != nil then
         @creationStart = @creationtime.split(",")[0]
         @creationEnd   = @creationtime.split(",")[1]
      end      

      nParams      = @query.split(":").length
      @system      = @query.split(":")[0]
      @mission     = @query.split(":")[1]
      @type        = @query.split(":")[2]
      @param       = nil
      begin
         @param       = @query.split(":")[3]
      rescue Exception => e
         @logger.error(e.to_s)
         raise e
      end
            
   end
   ## -----------------------------------------------------------
  
   ## Set the flag for debugging on.
   def setDebugMode
      @isDebugMode = true
      @logger.debug("ODataClient debug mode is on")
   end
   ## -----------------------------------------------------------


   ## -----------------------------------------------------------

   def exec_query

      ## --------------------------------------------
      if @isDebugMode == true then
         @logger.debug("exec_query => system - #{@system} | mission - #{@mission} | type : #{@type} | param : #{@param} | condition : #{@condition}")
      end
      ## --------------------------------------------

      if @urlCount == nil and @urlPaging == nil then
         ret = querySelect(@mission, @urlSelect, @urlPaging, @condition, @type)
         return ret
      end

      ## query count of products
      
      ret = queryCount(@urlCount, @condition)
      
      if @isDebugMode == true then
         @logger.debug("Found #{@iTotal} items")
      end
      
      if @iTotal == -1 or ret == false then
         return false
      end
                  
      ## --------------------------------------------
      ##
      ## Product Select      
      ret = querySelect(@mission, @urlSelect, @urlPaging, @condition, @type)           
      return ret
      
   end

   ## -------------------------------------------------------------
 private
   
   ## -------------------------------------------------------------

   ## --------------------------------------------
   ##
   ## Product Select 

   def querySelect(endpoint, urlSelect, urlPage, condition, mission)
      
      if @isDebugMode == true then
         @logger.debug("")
         @logger.debug("querySelect => endpoint    : #{endpoint}")
         @logger.debug("querySelect => urlSelect   : #{urlSelect}")
         @logger.debug("querySelect => urlPage     : #{urlPage}")
         @logger.debug("querySelect => condition   : #{condition}")
         @logger.debug("querySelect => mission     : #{mission}")
         @logger.debug("")
      end
      uri  = URI.parse(urlSelect)  
      http = Net::HTTP.new(uri.host, uri.port)
      http.open_timeout = 600
      http.read_timeout = 600
      http.use_ssl      = true
      
      ###############################################
      ## THIS SHOULD BECOME A PARAMETER
      http.verify_mode  = OpenSSL::SSL::VERIFY_NONE
      ###############################################
            
      request  = Net::HTTP::Get.new(uri.request_uri)

      if @user != "" and @user != nil then
         if @isDebugMode == true then
            @logger.debug("request.basic_auth(#{@user}, #{@password})")
         end         
         request.basic_auth(@user, @password)
      end

      iPending = @iTotal
      iSkip    = 0

      arrResponseBody = Array.new

=begin
      ## --------------------------------------------

      if @datetime != nil then
         if @bUseDateTime == true then
            urlSelect = "#{urlSelect.dup}#{condition} and #{@attributeDateAvailable} ge datetime'#{@datetime}'"
         else
            urlSelect = "#{urlSelect.dup}#{condition} and #{@attributeDateAvailable} ge #{@datetime}"
         end
      end

      if @sensingtime != nil then
         if @bUseDateTime == true then
            urlSelect = "#{urlSelect.dup}#{condition} and ContentDate/Start ge datetime'#{@sensingStart}' and ContentDate/Start lt datetime'#{@sensingEnd}'"
         else
            urlSelect = "#{urlSelect.dup}#{condition} and ContentDate/Start ge #{@sensingStart} and ContentDate/Start lt #{@sensingEnd}"
         end
      end

      if @creationtime != nil then
         if @bUseDateTime == true then
            urlSelect = "#{urlSelect.dup}#{condition} and #{@attributeDateAvailable} ge datetime'#{@creationStart}' and #{@attributeDateAvailable} lt datetime'#{@creationEnd}'"
         else
            urlSelect = "#{urlSelect.dup}#{condition} and #{@attributeDateAvailable} ge #{@creationStart} and #{@attributeDateAvailable} lt #{@creationEnd}"
         end
      end

      ## --------------------------------------------
=end
      ## --------------------------------------------
   
      uri      = URI.parse(urlSelect)
      cmdCurl  = ''
      if @user != "" and @user != nil then
         cmdCurl  = "curl -k -u #{@user}:#{@password} \'#{uri.scheme}://#{uri.host}:#{uri.port}#{uri.request_uri}\'"
      else
         cmdCurl  = "curl -k \'#{uri.scheme}://#{uri.host}:#{uri.port}#{uri.request_uri}\'"
      end
      ## -------------------------------------------- 
      if @isDebugMode == true then
         @logger.debug(cmdCurl)
      end
      ## --------------------------------------------
          
      request  = Net::HTTP::Get.new(uri.request_uri)   

      if @user != "" and @user != nil then
         if @isDebugMode == true then
            @logger.debug("request.basic_auth(#{@user}, #{@password})")
         end
         request.basic_auth(@user, @password)
      end

      response    = nil
      iRetry      = 1
      exception   = nil
      
      ## ---------------------
      ## loop to http request

      response = nil
      
      while response == nil and iRetry <= 5 do
         begin
            response = http.request(request)
            
            if @isDebugMode == true then
               @logger.debug("#{uri.scheme}://#{uri.host}#{uri.request_uri}")
               @logger.debug(response.code)
               @logger.debug(response.message)
            end

            # API_RESOURCE_FOUND               = "200"
            if response.code != "200" then
               raise "Error in request #{response.code} / #{response.message}"
            end

            if urlPage == nil then
               puts response.body
               return true
            end

         rescue Exception => e
            exception = e
            @logger.error("[DEC_614] I/F #{@system}: Failed request #{uri.scheme}://#{uri.host}#{uri.request_uri}")
            @logger.error(e.to_s)
            iRetry   = iRetry + 1
            response = nil
            sleep(5.0)
         end
      end
      
      
      ## ---------------------
      if response == nil then
         if @isDebugMode == true then
            @logger.debug(e.backtrace)
         end
         return false
         # raise exception
      end
      ## ---------------------
      
      ## type is carrying the mission id
      if @list_only == false then
         begin    
            createFileMetadata(endpoint, mission, response.body, iSkip)
         rescue Exception => e
            @logger.error(e.to_s)
            return false
         end
      end

      if @download == true then
         downloadItems(response.body)
      else
         listItems(response.body)
      end
         
      iPending = iPending - @topLimits
      iSkip    = iSkip    + @topLimits
   
      ## --------------------------------------------
   
      if iPending <= 0 then
         return true
      end
   
      ## --------------------------------------------
   
      ##
      ## Product Paging 

      while iPending > 0 do

         urlPaging   = "#{urlPage}#{iSkip}"
=begin
         urlPaging   = "#{urlPage}#{iSkip}#{condition}"

         if @sensingtime != nil then
            urlPaging   = "#{DHUS::API_URL_ODATA_PRODUCT_PAGING_BY_SENSING}#{iSkip}#{condition}"

            if @format == "csv" then
               urlPaging   = "#{DHUS::API_URL_ODATA_PRODUCT_PAGING_BY_SENSING_CSV}#{iSkip}#{condition}"
            end

            if @format == "json" then
               urlPaging   = "#{DHUS::API_URL_ODATA_PRODUCT_PAGING_BY_SENSING_JSON}#{iSkip}#{condition}"
            end        
         
         end

         ## -----------------------------------------
      
         if @datetime != nil then
            if @bUseDateTime == true then
               urlPaging = "#{urlPaging.dup} and #{@attributeDateAvailable} ge datetime'#{@datetime}'"
            else
               urlPaging = "#{urlPaging.dup} and #{@attributeDateAvailable} ge #{@datetime}"
            end
         end

         if @sensingtime != nil then
            if @bUseDateTime == true then
               urlPaging = "#{urlPaging.dup} and ContentDate/Start ge datetime'#{@sensingStart}' and ContentDate/Start lt datetime'#{@sensingEnd}'"
            else
               urlPaging = "#{urlPaging.dup} and ContentDate/Start ge #{@sensingStart} and ContentDate/Start lt #{@sensingEnd}"
            end
         end

         if @creationtime != nil then
            if @bUseDateTime == true then
               urlPaging = "#{urlPaging.dup} and #{@attributeDateAvailable} ge datetime'#{@creationStart}' and #{@attributeDateAvailable} lt datetime'#{@creationEnd}'"
            else
               urlPaging = "#{urlPaging.dup} and #{@attributeDateAvailable} ge #{@creationStart} and #{@attributeDateAvailable} lt #{@creationEnd}"
            end
         end
=end

         ## -----------------------------------------
      
         uri         = URI.parse(urlPaging)

         if @user != "" and @user != nil then
            cmdCurl     = "curl -k -u #{@user}:#{@password} \'#{uri.scheme}://#{uri.host}:#{uri.port}/#{uri.request_uri}\'"
         else
            cmdCurl     = "curl -k \'#{uri.scheme}://#{uri.host}:#{uri.port}/#{uri.request_uri}\'"
         end
         ## -------------------------------------------- 
         if @isDebugMode == true then
            @logger.debug(cmdCurl)
         end
         ## --------------------------------------------
         
         request     = Net::HTTP::Get.new(uri.request_uri)

         if @user != "" and @user != nil then
            request.basic_auth(@user, @password)
         end
         
         response    = nil
         iRetry      = 1
      
         while response == nil and iRetry <= 5 do

            begin
               response    = http.request(request)
 
               if response.code != DHUS::API_RESOURCE_FOUND then
                  raise "Error in request #{response.code} / #{response.message}"
               end            
            
            rescue Exception => e
               @logger.error("[DEC_614] I/F #{@system}: Failed #{uri.scheme}://#{uri.host}#{uri.request_uri}")
               @logger.error(e.to_s)
               if @isDebugMode == true then
                  @logger.debug(e.backtrace)
               end               
               iRetry   = iRetry + 1
               response = nil
               @logger.warn("Retry [#{iRetry}] #{uri.scheme}://#{uri.host}#{uri.request_uri}")
               sleep(30.0)
            end
         end
         
         ## type is carrying the mission id
         createFileMetadata(endpoint, mission, response.body, iSkip)

         if @download == true then
            downloadItems(response.body)
         else
            listItems(response.body)
         end
         iPending = iPending - @topLimits
         iSkip    = iSkip    + @topLimits
      end
      return true
   end

   ## --------------------------------------------
   ##
   ## Product Count 
   ##
   
   def queryCount(urlCount, condition)
      if @isDebugMode == true then
         @logger.debug("")
         @logger.debug("queryCount => urlCount : #{urlCount} | condition : #{condition}")
         @logger.debug("")
      end

=begin
      if @datetime != nil then
         if @bUseDateTime == true then
            urlCount = "#{urlCount}#{condition} and #{@attributeDateAvailable} ge datetime'#{@datetime}'"
         else
            urlCount = "#{urlCount}#{condition} and #{@attributeDateAvailable} ge #{@datetime}"
         end
      end

      if @sensingtime != nil then
         if @bUseDateTime == true then
            urlCount = "#{urlCount}#{condition} and ContentDate/Start ge datetime'#{@sensingStart}' and ContentDate/Start lt datetime'#{@sensingEnd}'"
         else
            urlCount = "#{urlCount}#{condition} and ContentDate/Start ge #{@sensingStart} and ContentDate/Start lt #{@sensingEnd}"
         end
      end

      ## https://scihub.copernicus.eu/dhus/odata/v1/Products?$filter=year(ContentDate/End)%20le%202015%20and%20month(IngestionDate)%20eq%2012

      ## curl -k -u user:password "https://scihub.copernicus.eu/dhus/odata/v1/Products?$filter=year(ContentDate/End)%20le%202015"

      ## https://scihub.copernicus.eu/dhus/odata/v1/Products?$filter=year(ContentDate/End)%20lt%202014%20and%20month(IngestionDate)%20eq%2012

      ## curl -k -u user:password 'https://scihub.copernicus.eu/dhus/odata/v1/Products?$filter=year(ContentDate/End)%20lt%202015%20and%20month(IngestionDate)%20eq%2012'

      if @creationtime != nil then
         if @bUseDateTime == true then
            urlCount = "#{urlCount}#{condition} and #{@attributeDateAvailable} ge datetime'#{@creationStart}' and #{@attributeDateAvailable} lt datetime'#{@creationEnd}'"
         else
            urlCount = "#{urlCount}#{condition} and #{@attributeDateAvailable} ge #{@creationStart} and #{@attributeDateAvailable} lt #{@creationEnd}"
         end
      end
=end
      uri      = URI.parse(urlCount)
      cmdCurl  = ''
      if @user != "" and @user != nil then
         cmdCurl  = "curl -k -u #{@user}:#{@password} \'#{uri.scheme}://#{uri.host}:#{uri.port}#{uri.request_uri}\'"
      else
         cmdCurl  = "curl -k \'#{uri.scheme}://#{uri.host}:#{uri.port}#{uri.request_uri}\'"
      end
      ## --------------------------------------------
      if @isDebugMode == true then
         @logger.debug(cmdCurl)
      end
      ## --------------------------------------------

      uri  = URI.parse(urlCount)        
      http = Net::HTTP.new(uri.host, uri.port)
      http.open_timeout = 600
      http.read_timeout = 600
      http.use_ssl      = true
      
      ###############################################
      ## THIS SHOULD BECOME A PARAMETER
      http.verify_mode  = OpenSSL::SSL::VERIFY_NONE
      ###############################################
      
      request              = Net::HTTP::Get.new(uri.request_uri)
      
      if @user != "" and @user != nil then
         if @isDebugMode == true then
            @logger.debug("request.basic_auth(#{@user}, #{@password})")
         end
         request.basic_auth(@user, @password)
      end

      response = nil   
      iRetry   = 0
      
      while response == nil and iRetry <= 5 do
         begin
            if iRetry != 0 then
               sleep(5.0)
               @logger.info("[DEC_255] I/F #{@system}: Retry [#{iRetry}] #{uri.scheme}://#{uri.host}#{uri.request_uri}")
            end
            response = http.request(request)
 
            if @isDebugMode == true then
               @logger.debug(response.code)
               @logger.debug(response.message)
               @logger.debug(response.body)
            end
         rescue Exception => e
            @logger.error("[DEC_614] I/F #{@system}: Failed request #{urlCount}")
            @logger.error("[DEC_614] I/F #{@system}: #{e.to_s}")
            if @isDebugMode == true then
               @logger.debug(e.backtrace)
            end
            iRetry   = iRetry + 1
            response = nil
         end
      end
            
      ## --------------------------------------------

      ## DHUS Openhub replies directly without any JSON or formatting

      if response == nil then 
         return false
      end
      
      @iTotal  = processCountReply(response.body)
      
      if @iTotal == -1 or response.code != DHUS::API_RESOURCE_FOUND then
         @logger.error("[DEC_614] I/F #{@system}: Error in request #{uri.request_uri} #{response.code} / #{response.message} / #{response.body}")
         return false
      end
                  
      ## --------------------------------------------
      
      return true

   end
   
   ## -------------------------------------------------------------

   ## create File with the query results
   def createFileMetadata(service_instance, mission, data, iSkip)
   
      if @isDebugMode == true then
         @logger.debug("ODataClient::createFileMetadata @full_path_dir : #{@full_path_dir} | mission : #{mission} | iSkip : #{iSkip}")
      end

      prevDir = Dir.pwd
      
      begin
         Dir.chdir(@full_path_dir)
      rescue Exception => e
         @logger.error("[DEC_799] I/F #{@system}: #{e.to_s}")
         raise e
      end
      
      filename = ""
   
      if @datetime != nil then
         filename = "DEC_OPER_OP#{@system.slice(0,4)}_#{mission.ljust(3,"_")}_FCOPS_#{@currentDate}_V#{@datetime.gsub("-","").gsub(":","").split(".")[0]}_#{@iTotal}_#{iSkip.to_s.rjust(@iTotal.to_s.length,'0')}.#{@format}"
      end

      if @creationtime != nil then
         if service_instance == "GNSS" then
            filename = "DEC_OPER_AGNSS_#{mission.ljust(3,"_")}_FCOPS_#{@currentDate}_V#{@creationStart.gsub("-","").gsub(":","").split(".")[0]}_#{@creationEnd.gsub("-","").gsub(":","").split(".")[0]}_#{@iTotal}_#{iSkip.to_s.rjust(@iTotal.to_s.length,'0')}.#{@format}"
         else
            filename = "DEC_OPER_OP#{@system.slice(0,4)}_#{mission.ljust(3,"_")}_FCOPS_#{@currentDate}_V#{@creationStart.gsub("-","").gsub(":","").split(".")[0]}_#{@creationEnd.gsub("-","").gsub(":","").split(".")[0]}_#{@iTotal}_#{iSkip.to_s.rjust(@iTotal.to_s.length,'0')}.#{@format}"
         end
      end
   
      if @sensingtime != nil then
         filename = "DEC_OPER_OP#{@system.slice(0,4)}_#{mission.ljust(3,"_")}_FCOPS_#{@currentDate}_V#{@sensingStart.gsub("-","").gsub(":","").split(".")[0]}_#{@sensingEnd.gsub("-","").gsub(":","").split(".")[0]}_#{@iTotal}_#{iSkip.to_s.rjust(@iTotal.to_s.length,'0')}.#{@format}"
      end
   
      if @creationtime == nil and @sensingtime == nil and @datetime == nil then
         filename = "DEC_OPER_OP#{@system.slice(0,4)}_#{mission.ljust(3,"_")}_FCOPS_#{@currentDate}_#{@iTotal}_#{iSkip.to_s.rjust(@iTotal.to_s.length,'0')}.#{@format}"
      end
      
      filenameTemp = ".TEMP_#{filename}"
      aFile = File.new(filenameTemp, File::CREAT|File::WRONLY) 
      aFile.write(data)   
      aFile.flush
      aFile.close
      begin
         File.rename(filenameTemp, filename)
      rescue Exception => e
         @logger.error("Could not rename #{filenameTemp} to #{filename}")
         @logger.error(e.to_s)
      end
      @logger.info("[DEC_257] I/F #{@system}: created #{filename}")
      Dir.chdir(prevDir)
   end
   ## -------------------------------------------------------------

   ## process count reply from the http body
   def processCountReply(body)
      # @logger.debug("ODataClient::processCountReply")
      if body.include?("odata") == true then
         # @logger.debug("ODataClient::processCountReply odata found")
         obj = JSON.parse(body)
         return obj["@odata.count"].to_i
      else
         # @logger.debug("ODataClient::processCountReply odata not found")
         return body.to_i   
      end      
   end
   ## -------------------------------------------------------------

   def listItems(body)
      if @isDebugMode == true then
         @logger.debug("ODataClient::listItems")
      end
      if body.include?("@odata") == true then
         obj = JSON.parse(body)
         # puts obj["value"].length.to_s + " items found"
         obj["value"].each{|item|
            if @isDebugMode == true then
               @logger.debug(item['Name'])
            end
            puts item['Name']
         }
      end
   end
   ## -------------------------------------------------------------

   ## It gets the http body reply
   def downloadItems(body)
      if @isDebugMode == true then
         @logger.debug("ODataClient::downloadItems")
      end

      if body.include?("@odata") == true then
         obj = JSON.parse(body)
                  
         obj["value"].each{|item|
            if @isDebugMode == true then
               @logger.debug(item)
            end
            download(item["Id"], item["Name"], item["ContentLength"])
         }
         
         return obj["count"].to_i
      else
         doc = Nokogiri::XML(body)
         doc.css('m|properties').each{|item|
            if @isDebugMode == true then
               @logger.debug(item)
            end
            download(item.css('d|Id').text, item.css('d|Name').text, item.css('d|ContentLength').text.to_i)
         }
      end    
   end
   ## -------------------------------------------------------------

   ## cmd = "curl -k -L -J -O -v -u #{@user}:#{@password} \"https://90.84.179.7/odata/v1/Products(#{uuid})/\\$value\" "

   def download(uuid, name, size)
      if @isDebugMode == true then
         @logger.debug("ODataClient::download(#{uuid}, #{name}, #{size})")
      end

      @logger.info("[DEC_259] I/F #{@system}: downloading #{name} / #{Filesize.from("#{size/1000.0} KB").pretty}") #\""
      
      prevDir = Dir.pwd
      
      Dir.chdir(@full_path_dir)
   
      before = DateTime.now
   
      cmd = nil
      if @serviceRootUri.include?("dhus") == true then
         cmd = "curl --progress-bar -k -L -J -O -u #{@user}:#{@password} \"#{@serviceRootUri}/odata/v1/Products(\'#{uuid}\')/\\$value\""
      else
         cmd = "curl --progress-bar -k -L -J -O -u #{@user}:#{@password} \"#{@serviceRootUri}/odata/v1/Products(#{uuid})/\\$value\""
      end
   
      if @isDebugMode == true then
         @logger.debug(cmd)
      end
      
      ret      = system(cmd)
      
      after    = DateTime.now
      elapsed  = ((after - before) * 24 * 60 * 60).to_f
      rate     = ((size/1000000.0)/elapsed).to_f

      if ret == false then
         @logger.error("[DEC_667] I/F #{@system}: failed download #{name} / #{rate.round(2)} MiB/s") #\""
      else
         @logger.info("[DEC_260] I/F #{@system}: downloaded #{name} / #{Filesize.from("#{size/1000.0} KB").pretty} / #{rate.round(2)} MiB/s") #\""
      end
       

     
      Dir.chdir(prevDir)
      return ret
   end
   ## -------------------------------------------------------------

end # class

end # module


