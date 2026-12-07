# frozen_string_literal: true

# @summary Encode strings for XML files
#
# This function can encode strings such that they can be used directly in XML files.
# It supports encoding for both XML text (CharData) or attribute values (AttValue).
#
# If a `Sensitive` string is passed, it is unwrapped for encoding and the result is
# returned as `Sensitive`.
Puppet::Functions.create_function(:'stdlib::xml_encode') do
  # @param str The string to encode
  # @param type Whether to encode for text or an attribute
  # @return Returns the encoded CharData or AttValue string suitable for use in XML
  # @example Creating an XML file from a template
  #   file { '/path/to/config.xml':
  #     ensure  => file,
  #     content => epp(
  #       'mymodule/config.xml.epp',
  #       {
  #         password => $password.stdlib::xml_encode,
  #       },
  #     ),
  #   }
  dispatch :xml_encode do
    param 'String', :str
    optional_param "Enum['text','attr']", :type
    return_type 'String'
  end

  # @param str The sensitive string to encode
  # @param type Whether to encode for text or an attribute
  # @return Returns the encoded CharData or AttValue string, as `Sensitive`
  # @example Encoding a sensitive value directly in a template
  #   <password><%= $password.stdlib::xml_encode %></password>
  dispatch :xml_encode_sensitive do
    param 'Sensitive[String]', :str
    optional_param "Enum['text','attr']", :type
    return_type 'Sensitive[String]'
  end

  def xml_encode(str, type = 'text')
    str.encode(xml: type.to_sym)
  end

  def xml_encode_sensitive(str, type = 'text')
    Puppet::Pops::Types::PSensitiveType::Sensitive.new(xml_encode(str.unwrap, type))
  end
end
