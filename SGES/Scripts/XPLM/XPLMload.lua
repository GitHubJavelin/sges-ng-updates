print ("ffi = require (\"ffi\")")


ffi = require ("ffi")

-- find the right lib to load
XPLMlib = ""
if SYSTEM == "IBM" then
    -- Windows OS (no path and file extension needed)
    XPLMlib = "XPLM_64"  -- 64bit
elseif SYSTEM == "LIN" then
    XPLMlib = "Resources/plugins/XPLM_64.so"  -- 64bit
elseif SYSTEM == "APL" then
    -- Mac OS (we need the path "Resources/plugins/" here for some reason)
    XPLMlib = "Resources/plugins/XPLM.framework/XPLM" -- 64bit and 32 bit
else
    return -- this should not happen
end

print ("XPLM = ffi.load(XPLMlib)")

-- load the lib and store in local variable
XPLM = ffi.load(XPLMlib)
-- create declarations of C types
cdefs = [[

    typedef struct {
    int                       structSize;
    float                     x;
    float                     y;
    float                     z;
    float                     pitch;
    float                     heading;
    float                     roll;
  } XPLMDrawInfo_t;

  typedef struct {
    int                       structSize;
    float                     locationX;
    float                     locationY;
    float                     locationZ;
    float                     normalX;
    float                     normalY;
    float                     normalZ;
    float                     velocityX;
    float                     velocityY;
    float                     velocityZ;
    int                       is_wet;
  } XPLMProbeInfo_t;


  typedef void *inRefcon;
  typedef void *XPLMDataRef;
  typedef void *XPLMObjectRef;
  typedef void *XPLMInstanceRef;
  typedef void *XPLMProbeRef;
  typedef int XPLMProbeType;
  typedef int XPLMProbeResult;

  typedef void (*XPLMObjectLoaded_f)(XPLMObjectRef inObject, void *inRefcon);

  typedef int (*XPLMGetDatai_f)(void *inRefcon);
  typedef void (*XPLMSetDatai_f)(void *inRefcon, int inValue);

  typedef float (*XPLMGetDataf_f)(void *inRefcon);
  typedef void (*XPLMSetDataf_f)(void *inRefcon, float inValue);

  typedef double (*XPLMGetDatad_f)(void *inRefcon);
  typedef void (*XPLMSetDatad_f)(void *inRefcon, double inValue);

  typedef int (*XPLMGetDatavi_f)(void *inRefcon,
                                  int *outValues,    /* Can be NULL */
                                  int inOffset,
                                  int inMax);
  typedef void (*XPLMSetDatavi_f)(void *inRefcon,
                                   int *inValues,
                                   int inOffset,
                                   int inCount);
  typedef int (*XPLMGetDatavf_f)(void *inRefcon,
                                  float *outValues,    /* Can be NULL */
                                  int inOffset,
                                  int inMax);
  typedef void (*XPLMSetDatavf_f)(void *inRefcon,
                                   float *inValues,
                                   int inOffset,
                                   int inCount);
  typedef int (*XPLMGetDatab_f)(void *inRefcon,
                                 void *outValue,    /* Can be NULL */
                                 int inOffset,
                                 int inMaxLength);
  typedef void (*XPLMSetDatab_f)(void *inRefcon,
                                  void *inValue,
                                  int inOffset,
                                  int inLength);

  XPLMDataRef XPLMRegisterDataAccessor(
                         const char *         inDataName,
                         int                  inDataType,
                         int                  inIsWritable,
                         XPLMGetDatai_f       inReadInt,
                         XPLMSetDatai_f       inWriteInt,
                         XPLMGetDataf_f       inReadFloat,
                         XPLMSetDataf_f       inWriteFloat,
                         XPLMGetDatad_f       inReadDouble,
                         XPLMSetDatad_f       inWriteDouble,
                         XPLMGetDatavi_f      inReadIntArray,
                         XPLMSetDatavi_f      inWriteIntArray,
                         XPLMGetDatavf_f      inReadFloatArray,
                         XPLMSetDatavf_f      inWriteFloatArray,
                         XPLMGetDatab_f       inReadData,
                         XPLMSetDatab_f       inWriteData,
                         void *               inReadRefcon,
                         void *               inWriteRefcon);

  XPLMObjectRef XPLMLoadObject( const char *inPath);
  void XPLMLoadObjectAsync( const char * inPath, XPLMObjectLoaded_f inCallback, void *inRefcon);

  XPLMInstanceRef XPLMCreateInstance(XPLMObjectRef obj, const char **datarefs);
  void XPLMInstanceSetPosition(XPLMInstanceRef instance, const XPLMDrawInfo_t *new_position, const float *data);

  XPLMProbeRef XPLMCreateProbe(XPLMProbeType inProbeType);
  XPLMProbeResult XPLMProbeTerrainXYZ( XPLMProbeRef inProbe, float inX, float inY, float inZ, XPLMProbeInfo_t *outInfo);

  void XPLMUnregisterDataAccessor(XPLMDataRef inDataRef);
  void XPLMDestroyInstance(XPLMInstanceRef instance);
  void XPLMUnloadObject(XPLMObjectRef inObject);
  void XPLMDestroyProbe(XPLMProbeRef inProbe);


  void XPLMWorldToLocal( double inLatitude, double inLongitude, double inAltitude, double *outX, double *outY, double *outZ);
  void XPLMLocalToWorld( double inX, double inY, double inZ, double *outLatitude, double *outLongitude, double *outAltitude);

  void XPLMGetSystemPath(char * outSystemPath);
  void XPLMSetAircraftModel(int                  inIndex, const char *         inAircraftPath );
  XPLMDataRef XPLMFindDataRef(const char *inDataRefName);
  int  XPLMGetDatab(XPLMDataRef          inDataRef,
                     void *               outValue,    /* Can be NULL */
                     int                  inOffset,
                     int                  inMaxBytes);


    typedef void* XPLMNavRef;
    typedef int XPLMNavType;

    XPLMNavRef XPLMFindNavAid(
        const char* inNameFragment,
        const char* inID,
        float* inLatitude,
        float* inLongitude,
        XPLMNavRef inStart,
        XPLMNavType inType
    );

    void XPLMGetNavAidInfo(
        XPLMNavRef inRef,
        XPLMNavType* outType,
        float* outLatitude,
        float* outLongitude,
        float* outHeight,
        int* outFrequency,
        float *outHeading,
        char* outID,
        char* outName,
        char* outReg
    );
]]

--~ XPLM_API void       XPLMGetNavAidInfo(
                         --~ XPLMNavRef           inRef,
                         --~ XPLMNavType *        outType,    /* Can be NULL */
                         --~ float *              outLatitude,    /* Can be NULL */
                         --~ float *              outLongitude,    /* Can be NULL */
                         --~ float *              outHeight,    /* Can be NULL */
                         --~ int *                outFrequency,    /* Can be NULL */
                         --~ float *              outHeading,    /* Can be NULL */
                         --~ char *               outID,    /* Can be NULL */
                         --~ char *               outName,    /* Can be NULL */
                         --~ char *               outReg);    /* Can be NULL */

                         
-- 	  void XPLMSetAircraftModel(int                  inIndex, const char *         inAircraftPath ); -- is for threat module
-- add these types to the FFI:
ffi.cdef(cdefs)
-- Variables to handle C pointers
char_str = ffi.new("char[256]")
datarefs_addr = ffi.new("const char**")
dataref_name = ffi.new("char[150]")         -- define the length of the string to store the name of the dataref. can be longer but not shorter
dataref_register7 = ffi.new("XPLMDataRef")
dataref_array2 = ffi.new("const char*[2]")  -- this is for the signboard, one dataref and one null dataref
objpos_addr =  ffi.new("const XPLMDrawInfo_t*")
objpos_value = ffi.new("XPLMDrawInfo_t[1]")
float_addr = ffi.new("const float*")
float_value = ffi.new("float[1]")
probeinfo_addr =  ffi.new("XPLMProbeInfo_t*")
probeinfo_value = ffi.new("XPLMProbeInfo_t[1]")
probetype = ffi.new("int[1]");

x1_value = ffi.new("double[1]")
y1_value = ffi.new("double[1]")
z1_value = ffi.new("double[1]")


outX = ffi.new("double[1]")
outY = ffi.new("double[1]")
outZ = ffi.new("double[1]")

acf_livery_path_dr = ffi.new("XPLMDataRef")
acf_livery_path_dr = XPLM.XPLMFindDataRef("sim/aircraft/view/acf_livery_path");
buffer  = ffi.new("char[256]")
n = XPLM.XPLMGetDatab(acf_livery_path_dr, buffer, 0, 255)
AircraftPath = ffi.string(buffer)
    
-- to store in values of the local nature of the terrain (wet / land)
terrain_nature = ffi.new("int[1]")




print ("XPLM library loaded.")


--~ print("SCRIPT_DIRECTORY = " .. tostring(SCRIPT_DIRECTORY))
--~ print("MODULES_DIRECTORY = " .. tostring(MODULES_DIRECTORY))
print("SYSTEM = " .. tostring(SYSTEM))
--~ print("SYSTEM_ARCHITECTURE = " .. tostring(SYSTEM_ARCHITECTURE))
--~ print("SUPPORTS_FLOATING_WINDOWS = " .. tostring(SUPPORTS_FLOATING_WINDOWS))
--~ print("PLANE_ICAO = " .. tostring(PLANE_ICAO))
--~ print("PLANE_AUTHOR = " .. tostring(PLANE_AUTHOR))
print("AIRCRAFT_FILENAME = " .. tostring(AIRCRAFT_FILENAME))
--~ print("AIRCRAFT_PATH = " .. tostring(AIRCRAFT_PATH))


xplm_Nav_Unknown	= 0
xplm_Nav_Airport	= 1
xplm_Nav_NDB	= 2
xplm_Nav_VOR	= 4
xplm_Nav_ILS	= 8 --// ILS is in use in SGES
xplm_Nav_Localizer	= 16
xplm_Nav_GlideSlope	= 32
xplm_Nav_OuterMarker	= 64
xplm_Nav_MiddleMarker	= 128
xplm_Nav_InnerMarker	= 256
xplm_Nav_Fix	=512
xplm_Nav_DME	=1024
xplm_Nav_LatLon	=2048
xplm_Nav_TACAN	=4096

--~ XPLMNavType

--~ These enumerations define the different types of navaids. They are each defined with a separate bit so that they may be bit-wise added together to form sets of nav-aid types.

--~ NOTE: xplm_Nav_LatLon is a specific lat-lon coordinate entered into the FMS. It will not exist in the database, and cannot be programmed into the FMS. Querying the FMS for navaids will return it. Use XPLMSetFMSEntryLatLon to set a lat/lon waypoint.

--~ Name	Value	Description
--~ xplm_Nav_Unknown	"0"	
--~ xplm_Nav_Airport	"1"	
--~ xplm_Nav_NDB	"2"	
--~ xplm_Nav_VOR	"4"	
--~ xplm_Nav_ILS	"8"	
--~ xplm_Nav_Localizer	"16"	
--~ xplm_Nav_GlideSlope	"32"	
--~ xplm_Nav_OuterMarker	"64"	
--~ xplm_Nav_MiddleMarker	"128"	
--~ xplm_Nav_InnerMarker	"256"	
--~ xplm_Nav_Fix	"512"	
--~ xplm_Nav_DME	"1024"	
--~ xplm_Nav_LatLon	"2048"	
--~ xplm_Nav_TACAN	"4096"	



function XPLMFindNavAid(name, id, latitude, longitude, start, navType)

    local lat = nil
    local lon = nil

    if latitude ~= nil then
        lat = ffi.new("float[1]", latitude)
    end

    if longitude ~= nil then
        lon = ffi.new("float[1]", longitude)
    end

    local result = XPLM.XPLMFindNavAid(
        name,
        id,
        lat,
        lon,
        start,
        navType
    )

    if result == nil then
        return nil
    end

    return result
end


function XPLMGetNavAidInfo(navRef)

    if navRef == nil then
        return nil
    end

    local navType = ffi.new("int[1]")
    local latitude = ffi.new("float[1]")
    local longitude = ffi.new("float[1]")
    local height = ffi.new("float[1]")
    local frequency = ffi.new("int[1]")
    local heading = ffi.new("float[1]")

    local id = ffi.new("char[256]")
    local name = ffi.new("char[256]")
    local region = ffi.new("char[256]")

    XPLM.XPLMGetNavAidInfo(
        navRef,
        navType,
        latitude,
        longitude,
        height,
        frequency,
        heading,
        id,
        name,
        region
    )

    return
        navType[0],
        latitude[0],
        longitude[0],
        height[0],
        frequency[0],
        heading[0],
        ffi.string(id),
        ffi.string(name)
end


function XPLMGetNavAidInfoLocalOutput(navRef)

    if navRef == nil then
        return nil
    end

    local navType = ffi.new("int[1]")
    local latitude = ffi.new("float[1]")
    local longitude = ffi.new("float[1]")
    local height = ffi.new("float[1]")
    local frequency = ffi.new("int[1]")
    local heading = ffi.new("float[1]")

    local id = ffi.new("char[256]")
    local name = ffi.new("char[256]")
    local region = ffi.new("char[256]")

    XPLM.XPLMGetNavAidInfo(
        navRef,
        navType,
        latitude,
        longitude,
        height,
        frequency,
        heading,
        id,
        name,
        region
    )

    -- Convertir latitude/longitude en coordonnées locales X/Z
    local localX = ffi.new("double[1]")
    local localY = ffi.new("double[1]")
    local localZ = ffi.new("double[1]")

    XPLM.XPLMWorldToLocal(
        latitude[0],
        longitude[0],
        height[0],
        localX,
        localY,
        localZ
    )

    return
        navType[0],
        localX[0],
        localZ[0],
        height[0],
        frequency[0],
        heading[0],
        ffi.string(id),
        ffi.string(name)
end
