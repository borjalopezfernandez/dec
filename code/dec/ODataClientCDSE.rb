#!/usr/bin/env ruby

require 'rubygems'

require 'ctc/API_CDSE'
require 'dec/ODataClientBase'

module DEC

class ODataClientCDSE < ODataClientBase
   
   ## -------------------------------------------------------------
   
   def initialize(user, password, query, creationtime, datetime, sensingtime, full_path_dir, download, logger, list_only = false, debug = false)
      
      super(user, password, query, creationtime, datetime, sensingtime, full_path_dir, download, logger, list_only, debug)

      # self.setDebugMode

      if @isDebugMode == true then
         @logger.debug("ODataClientCDSE initialize with query: #{query}, creationtime: #{creationtime}, datetime: #{datetime}, sensingtime: #{sensingtime}, full_path_dir: #{full_path_dir}, download: #{download}, list_only: #{list_only}")
      end

      @product_type = nil
      for product_type in CDSE::LIST_OF_PRODUCT_TYPES do
         if query.include?(product_type) then
            @product_type = product_type
            break
         end
      end

      if @product_type == nil then
         raise "ODataClientCDSE initialize: No valid product type found in query: #{query}"
      end

      # S3A_SL_1_RBT____20261214T133225_20261214T133525_20261214T152028_0179_147_195_3780_PS1_O_NR_005.SEN3

      if query.include?(".SEN3") then
         filename = query.split("CDSE:")[1]
         
         @urlSelect   = CDSE::API_URL_ODATA_PRODUCT_SELECT_NAME + "'#{filename}'"
         @urlCount    = nil
         @urlPaging   = nil
         if @isDebugMode == true then
            @logger.debug("ODataClientCDSE initialize with filename: #{filename}")
            @logger.debug("#{@urlSelect}")
         end
         return
      end

      @topLimits   = CDSE::API_TOP_LIMIT_ITEMS

      @urlCount    = CDSE::API_URL_ODATA_PRODUCT_COUNT
      @urlSelect   = CDSE::API_URL_ODATA_PRODUCT_SELECT_ID
      @urlPaging   = CDSE::API_URL_ODATA_PRODUCT_PAGING

      if query.include?("S3") and query.include?("OL_1_ERR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3_OL_1_ERR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_SENTINEL3_OL_1_ERR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3_OL_1_ERR___
      end

      if query.include?("S3") and query.include?("OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_SENTINEL3_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3_OL_1_EFR___
      end

      if query.include?("S3") and query.include?("SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_SENTINEL3_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3_SL_1_RBT___
      end

      if query.include?("S3A") and query.include?("OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_OL_1_EFR___
      end

      if query.include?("S3B") and query.include?("OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_OL_1_EFR___
      end

      if query.include?("S3C") and query.include?("OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_OL_1_EFR___
      end

      if query.include?("S3A") and query.include?("NR_OL_1_ERR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_NR_OL_1_ERR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_NR_OL_1_ERR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_NR_OL_1_ERR___
      end

      if query.include?("S3B") and query.include?("NR_OL_1_ERR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_NR_OL_1_ERR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_NR_OL_1_ERR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_NR_OL_1_ERR___
      end

      if query.include?("S3C") and query.include?("NR_OL_1_ERR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_NR_OL_1_ERR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_NR_OL_1_ERR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_NR_OL_1_ERR___
      end

      if query.include?("S3A") and query.include?("NR_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_NR_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_NR_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_NR_OL_1_EFR___
      end

      if query.include?("S3B") and query.include?("NR_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_NR_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_NR_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_NR_OL_1_EFR___
      end

      if query.include?("S3C") and query.include?("NR_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_NR_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_NR_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_NR_OL_1_EFR___
      end

      if query.include?("S3A") and query.include?("NT_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_NT_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_NT_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_NT_OL_1_EFR___
      end

      if query.include?("S3B") and query.include?("NT_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_NT_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_NT_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_NT_OL_1_EFR___
      end

      if query.include?("S3C") and query.include?("NT_OL_1_EFR___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_NT_OL_1_EFR___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_NT_OL_1_EFR___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_NT_OL_1_EFR___
      end

      if query.include?("S3A") and query.include?("NR_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_NR_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_NR_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_NR_SL_1_RBT___
      end

      if query.include?("S3B") and query.include?("NR_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_NR_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_NR_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_NR_SL_1_RBT___
      end

      if query.include?("S3C") and query.include?("NR_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_NR_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_NR_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_NR_SL_1_RBT___
      end

      if query.include?("S3A") and query.include?("NT_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3A_NT_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3A_NT_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3A_NT_SL_1_RBT___
      end

      if query.include?("S3B") and query.include?("NT_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3B_NT_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3B_NT_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3B_NT_SL_1_RBT___
      end

      if query.include?("S3C") and query.include?("NT_SL_1_RBT___") then
         @urlCount    = CDSE::API_URL_ODATA_COUNT_SENTINEL3C_NT_SL_1_RBT___
         @urlSelect   = CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3C_NT_SL_1_RBT___
         @urlPaging   = CDSE::API_URL_ODATA_SELECT_PAGING_SENTINEL3C_NT_SL_1_RBT___
      end

      if @sensingtime != nil then

         if @isDebugMode == true then
            @logger.debug("ODataClientCDSE initialize with sensingtime  : #{sensingtime}")
         end

         sensingtime_start = sensingtime.split(",")[0]
         sensingtime_end   = sensingtime.split(",")[1]

         
         # @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_start}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_end}"
         # @urlSelect   = "#{@urlSelect.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_start}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_end}&$orderby=ContentDate/Start asc&$top=1000"
         # @urlPaging   = "#{@urlPaging.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_start}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_end}&$orderby=ContentDate/Start asc&$top=1000&$skip="

         @urlCount    = "#{@urlCount.dup} and ( (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_LT} #{sensingtime_end}) or (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_LT} #{sensingtime_end}) )"
         @urlSelect   = "#{@urlSelect.dup} and ( (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_LT} #{sensingtime_end}) or (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_LT} #{sensingtime_end}) )&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{@urlPaging.dup} and ( (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_START_LT} #{sensingtime_end}) or (#{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_GT} #{sensingtime_start} and #{CDSE::API_ODATA_CONDITION_CONTENTDATE_END_LT} #{sensingtime_end}) )&$orderby=ContentDate/Start asc&$top=1000&$skip="


=begin   
         @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_end}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_start}"
         @urlSelect   = "#{@urlSelect.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_end}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_start}&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{@urlPaging.dup}#{CDSE::API_ODATA_FILTER_CONTENTDATE_START} #{sensingtime_end}#{CDSE::API_ODATA_FILTER_CONTENTDATE_END} #{sensingtime_start}&$orderby=ContentDate/Start asc&$top=1000&$skip="
=end      
      end
      
      if @datetime != nil then
         @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}"
         @urlSelect   = "#{@urlSelect.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{@urlPaging.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000&$skip="
      end

      if @isDebugMode == true then
         @logger.debug("ODataClientCDSE PublicationDate urlCount  : #{@urlCount}")
         @logger.debug("ODataClientCDSE PublicationDate urlSelect : #{@urlSelect}")
         @logger.debug("ODataClientCDSE PublicationDate urlPaging : #{@urlPaging}")
      end

=begin
      if @datetime != nil and query.include?("OL_1_ERR___") then
         @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}"
         @urlSelect   = "#{CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3_OL_1_ERR___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{CDSE::API_URL_ODATA_SELECT_PAGING_BASE_SENTINEL3_OL_1_ERR___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000&$skip="
      end

      if @datetime != nil and query.include?("OL_1_EFR___") then
         @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}"
         @urlSelect   = "#{CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3_OL_1_EFR___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{CDSE::API_URL_ODATA_SELECT_PAGING_BASE_SENTINEL3_OL_1_EFR___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000&$skip="
      end

      if @datetime != nil and query.include?('SL_1_RBT___') then
         @urlCount    = "#{@urlCount.dup}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}"
         @urlSelect   = "#{CDSE::API_URL_ODATA_SELECT_BASE_SENTINEL3_SL_1_RBT___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000"
         @urlPaging   = "#{CDSE::API_URL_ODATA_SELECT_PAGING_BASE_SENTINEL3_SL_1_RBT___}#{CDSE::API_ODATA_FILTER_PUBLICATIONDATE}#{datetime}&$orderby=ContentDate/Start asc&$top=1000&$skip="
      end
=end

      if @param != nil then
         @condition   = "#{@condition.dup} and substringof(%27#{@param}%27,Name)"
         @urlCount    = "#{@urlCount.dup}#{@condition}#{CDSE::APID_ODATA_COUNT_SUFFIX}"
      end
      
      @serviceRootUri         = CDSE::API_ROOT
      @attributeDateAvailable = CDSE::API_ODATA_ATTRIBUTE_DATE_AVAILABILITY
      @bUseDateTime           = true 
   end
   ## -----------------------------------------------------------
  
end # class

end # module


