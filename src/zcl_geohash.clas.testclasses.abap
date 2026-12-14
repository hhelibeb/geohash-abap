*"* use this source file for your ABAP unit test classes

class ltc_geohash definition final for testing
duration short risk level harmless.

  private section.

    types: begin of ty_geohash,
             latitude  type zcl_geohash=>ty_tude,
             longitude type zcl_geohash=>ty_tude,
             hash      type string,
           end of ty_geohash.
    types ty_geohash_t type standard table of ty_geohash with empty key.

    types: begin of ty_validation,
             hash  type string,
             valid type abap_bool,
           end of ty_validation.
    types ty_validation_t type standard table of ty_validation with empty key.

    types: begin of ty_neighbors,
             hash      type string,
             neighbors type zcl_geohash=>ty_hash_t,
           end of ty_neighbors.

    types ty_neighbors_t type standard table of ty_neighbors with empty key.

    methods: encode_test for testing.
    methods: encode_length_test for testing.
    methods: decode_test for testing.
    methods: roundtrip_test for testing.
    methods: validate_test for testing.
    methods: neighbors_test for testing.
    methods: encode_boundary_test for testing.
    methods: decode_invalid_test for testing.
    methods: neighbors_edge_test for testing.
    methods: neighbors_pole_test for testing.
    methods: neighbors_properties_test for testing.

endclass.

class ltc_geohash implementation.

  method encode_test.

    data: encode_test_data type ty_geohash_t.

    encode_test_data = value #(
      ( hash = 'sb54v4xk18jg' latitude = '0.497818518'  longitude = '38.19850525'  )
      ( hash = '00upjeyjb54g' latitude = '-84.52917818' longitude = '-174.1250573' )
      ( hash = 'kkfwu0udnhxk' latitude = '-17.09023839' longitude = '14.94785328'  )
      ( hash = 'gp2cx4ywjhyj' latitude = '86.06108453'  longitude = '-43.62854601' )
      ( hash = 'h0g4tmrp0cut' latitude = '-85.31174589' longitude = '4.459114168'  )
      ( hash = 'v471duxnbttv' latitude = '57.94583029'  longitude = '49.34924197'  )
      ( hash = 'h78n33z47k3j' latitude = '-69.20384412' longitude = '11.31468581'  )
      ( hash = 'gvtw7yer4bhh' latitude = '77.07304075'  longitude = '-3.346243298' )
      ( hash = '0fqwy0pgxxwj' latitude = '-76.15658458' longitude = '-136.8347301' )
      ( hash = 'dj53wuppzfrx' latitude = '28.41198826'  longitude = '-85.12310079' )
    ).

    loop at encode_test_data assigning field-symbol(<test_data>).

      data(result) = zcl_geohash=>encode(
                       latitude  = <test_data>-latitude
                       longitude = <test_data>-longitude
                       length    = 12
                     ).
      cl_abap_unit_assert=>assert_equals(
        act = result
        exp = <test_data>-hash
        msg = 'result:' && result && '<>' && <test_data>-hash
      ).
    endloop.

  endmethod.

  method encode_length_test.

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = 0 )
      exp = ``
      msg = 'Length 0'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = -1 )
      exp = ``
      msg = 'Negative length'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = 1 )
      exp = `s`
      msg = 'Length 1'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = 13 )
      exp = `s00000000000`
      msg = 'Length greater than maximum (13)'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = 100 )
      exp = `s00000000000`
      msg = 'Length greater than maximum (100)'
    ).

  endmethod.

  method decode_test.

    data: decode_test_data type ty_geohash_t.

    decode_test_data = value #(
     ( hash = 'sb54v4xk18jg' latitude = '0.49781858'   longitude = '38.19850517'  )
     ( hash = '7zzzzzzz'     latitude = '-0.00008583'  longitude = '-0.00017166'  )
     ( hash = '7ZZZZZZZ'     latitude = '-0.00008583'  longitude = '-0.00017166'  )
     ( hash = 'jfztj3cper'   latitude = '-73.64140302' longitude = '89.52910602'  )
     ( hash = '9xzwj4trc'    latitude = '44.66352224'  longitude = '-101.72612429'  )
    ).

    loop at decode_test_data assigning field-symbol(<test_data>).
      zcl_geohash=>decode(
         exporting
           geohash = <test_data>-hash
         importing
           latitude  = data(latitude)
           longitude = data(longitude)
      ).
      cl_abap_unit_assert=>assert_equals(
        act = latitude
        exp = <test_data>-latitude
        msg = 'latitude:' && latitude && '<>' && <test_data>-latitude
      ).
      cl_abap_unit_assert=>assert_equals(
        act = longitude
        exp = <test_data>-longitude
        msg = 'longitude:' && longitude && '<>' && <test_data>-longitude
      ).
    endloop.

  endmethod.

  method roundtrip_test.

    data(hashes) = value string_table(
      ( `0` )
      ( `z` )
      ( `s` )
      ( `80` )
      ( `wx4g` )
      ( `ezs42` )
      ( `7zzzzzzz` )
      ( `s0000000` )
      ( `wxfzbxvr` )
      ( `y84b08j2` )
      ( `000000000000` )
      ( `zzzzzzzzzzzz` )
      ( `sb54v4xk18jg` )
      ( `00upjeyjb54g` )
      ( `kkfwu0udnhxk` )
    ).

    loop at hashes assigning field-symbol(<hash>).

      zcl_geohash=>decode(
        exporting
          geohash   = <hash>
        importing
          latitude  = data(latitude)
          longitude = data(longitude)
      ).

      data(actual) = zcl_geohash=>encode(
        longitude = longitude
        latitude  = latitude
        length    = strlen( <hash> )
      ).

      cl_abap_unit_assert=>assert_equals(
        act = actual
        exp = <hash>
        msg = |Roundtrip failed: { <hash> }|
      ).

    endloop.

  endmethod.

  method validate_test.

    data: validate_test_data type ty_validation_t.

    validate_test_data = value #(
      ( hash = `0`               valid = abap_true )
      ( hash = `z`               valid = abap_true )
      ( hash = `Wx4G`            valid = abap_true )
      ( hash = 'sb54v4xk18jg'    valid = abap_true )
      ( hash = '00upjeyjb54g'    valid = abap_true )
      ( hash = 'kkfwu0udnhxk'    valid = abap_true )
      ( hash = 'gp2cx4ywjhyj'    valid = abap_true )
      ( hash = 'h0g4tmrp0cut'    valid = abap_true )
      ( hash = 'v471duxnbttv'    valid = abap_true )
      ( hash = 'h78n33z47k3j'    valid = abap_true )
      ( hash = 'H78N33Z47K3J'    valid = abap_true )
      ( hash = 'gvtw7yer4bhh'    valid = abap_true )
      ( hash = 'GVTW7YER4BHH'    valid = abap_true )
      ( hash = '0fqwy0pgxxwj'    valid = abap_true )
      ( hash = '0FQWY0PGXXWJ'    valid = abap_true )
      ( hash = 'dj53wuppzfrx'    valid = abap_true )
      ( hash = ``                valid = abap_false )
      ( hash = `   `             valid = abap_false )
      ( hash = `wx 4g`           valid = abap_false )
      ( hash = `wx4g `           valid = abap_false )
      ( hash = 'dj53wuppzfrxzz'  valid = abap_false )
      ( hash = 'dj53wuppzfrx1'   valid = abap_false )
      ( hash = 'a3zs'            valid = abap_false )
      ( hash = 'ccc[]'           valid = abap_false )
      ( hash = '%sl3'            valid = abap_false )
      ( hash = 'leftxxzzc'       valid = abap_false )
      ( hash = 'ics123'          valid = abap_false )
      ( hash = 'IcS123'          valid = abap_false )
      ( hash = 'omthxxxqls'      valid = abap_false )
      ( hash = '\7zzzzz'         valid = abap_false )
    ).

    loop at validate_test_data assigning field-symbol(<test_data>).
      data(result) = zcl_geohash=>validate( <test_data>-hash ).
      cl_abap_unit_assert=>assert_equals(
        act = result
        exp = <test_data>-valid
        msg = |valid({ <test_data>-hash }):{ result }<>{ <test_data>-valid }|
      ).
    endloop.

  endmethod.

  method neighbors_test.

    data: neighbors_test_data type ty_neighbors_t.

    neighbors_test_data = value #(
      ( hash = 'wx4g' neighbors = value #(
                        ( hash = 'wx4e' )
                        ( hash = 'wx4s' )
                        ( hash = 'wx4u' )
                        ( hash = 'wx4d' )
                        ( hash = 'wx4f' )
                        ( hash = 'wx5h' )
                        ( hash = 'wx55' )
                        ( hash = 'wx54' )
                      )
      )
      ( hash = 'wxfzbxvr' neighbors = value #(
                        ( hash = 'y84b08j2' )
                        ( hash = 'wxfzbxvq' )
                        ( hash = 'wxfzbxvx' )
                        ( hash = 'wxfzbxvp' )
                        ( hash = 'y84b08j8' )
                        ( hash = 'y84b08j0' )
                        ( hash = 'wxfzbxvw' )
                        ( hash = 'wxfzbxvn' )
                      )
      )
      ( hash = 'y84b08j2' neighbors = value #(
                        ( hash = 'y84b08j3' )
                        ( hash = 'y84b08j8' )
                        ( hash = 'wxfzbxvr' )
                        ( hash = 'y84b08j0' )
                        ( hash = 'y84b08j9' )
                        ( hash = 'y84b08j1' )
                        ( hash = 'wxfzbxvx' )
                        ( hash = 'wxfzbxvp' )
                      )
      )
      ( hash = 'ezs42' neighbors = value #(
                        ( hash = 'ezefr' )
                        ( hash = 'ezs43' )
                        ( hash = 'ezefx' )
                        ( hash = 'ezs48' )
                        ( hash = 'ezs49' )
                        ( hash = 'ezefp' )
                        ( hash = 'ezs40' )
                        ( hash = 'ezs41' )
                      )
      )
    ).

    loop at neighbors_test_data assigning field-symbol(<test_data>).

      data(result) = zcl_geohash=>neighbors( <test_data>-hash ).

      sort: result by hash,
            <test_data>-neighbors by hash.

      cl_abap_unit_assert=>assert_equals(
        act = result
        exp = <test_data>-neighbors
        msg = |Neighbors of { <test_data>-hash }|
      ).

    endloop.

  endmethod.

  method neighbors_edge_test.

    data(expected) = value zcl_geohash=>ty_hash_t(
      ( hash = '2p' )
      ( hash = '2r' )
      ( hash = '81' )
      ( hash = '82' )
      ( hash = '83' )
      ( hash = 'rz' )
      ( hash = 'xb' )
      ( hash = 'xc' )
    ).

    data(actual) = zcl_geohash=>neighbors( '80' ).

    sort: actual   by hash,
          expected by hash.

    cl_abap_unit_assert=>assert_equals(
      act = actual
      exp = expected
      msg = 'Neighbors of 80 across antimeridian'
    ).

    data(upper_result) = zcl_geohash=>neighbors( 'WX4G' ).
    data(lower_result) = zcl_geohash=>neighbors( 'wx4g' ).

    sort: upper_result by hash,
          lower_result by hash.

    cl_abap_unit_assert=>assert_equals(
      act = upper_result
      exp = lower_result
      msg = 'Neighbors case insensitivity'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( zcl_geohash=>neighbors( 'aaaa' ) )
      exp = 0
      msg = 'Neighbors of invalid geohash'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = lines( zcl_geohash=>neighbors( `` ) )
      exp = 0
      msg = 'Neighbors of empty geohash'
    ).

  endmethod.

  method neighbors_pole_test.

    data(pole_test_data) = value ty_neighbors_t(
      ( hash = 'z' neighbors = value #(
                       ( hash = '8' )
                       ( hash = 'b' )
                       ( hash = 'w' )
                       ( hash = 'x' )
                       ( hash = 'y' )
                     )
      )
      ( hash = '0' neighbors = value #(
                       ( hash = '1' )
                       ( hash = '2' )
                       ( hash = '3' )
                       ( hash = 'p' )
                       ( hash = 'r' )
                     )
      )
      ( hash = 'zz' neighbors = value #(
                        ( hash = 'bn' )
                        ( hash = 'bp' )
                        ( hash = 'zw' )
                        ( hash = 'zx' )
                        ( hash = 'zy' )
                      )
      )
      ( hash = '00' neighbors = value #(
                        ( hash = '01' )
                        ( hash = '02' )
                        ( hash = '03' )
                        ( hash = 'pb' )
                        ( hash = 'pc' )
                      )
      )
      ( hash = 'zb' neighbors = value #(
                        ( hash = '8p' )
                        ( hash = 'b0' )
                        ( hash = 'b1' )
                        ( hash = 'xx' )
                        ( hash = 'xz' )
                        ( hash = 'z8' )
                        ( hash = 'z9' )
                        ( hash = 'zc' )
                      )
      )
    ).

    loop at pole_test_data assigning field-symbol(<test_data>).

      data(actual) = zcl_geohash=>neighbors( <test_data>-hash ).

      sort: actual by hash,
            <test_data>-neighbors by hash.

      cl_abap_unit_assert=>assert_equals(
        act = actual
        exp = <test_data>-neighbors
        msg = |Pole neighbors of { <test_data>-hash }|
      ).

    endloop.

  endmethod.

  method neighbors_properties_test.

    data(hashes) = value string_table(
      ( `0` )
      ( `z` )
      ( `s` )
      ( `80` )
      ( `zz` )
      ( `00` )
      ( `zb` )
      ( `wx4g` )
      ( `ezs42` )
      ( `wxfzbxvr` )
      ( `000000000000` )
      ( `zzzzzzzzzzzz` )
    ).

    loop at hashes assigning field-symbol(<hash>).

      data(actual) = zcl_geohash=>neighbors( <hash> ).
      data(unique) = actual.
      sort unique by hash.
      delete adjacent duplicates from unique comparing hash.

      cl_abap_unit_assert=>assert_equals(
        act = lines( unique )
        exp = lines( actual )
        msg = |Neighbors must be unique for { <hash> }|
      ).

      loop at actual assigning field-symbol(<neighbor>).

        cl_abap_unit_assert=>assert_equals(
          act = strlen( <neighbor>-hash )
          exp = strlen( <hash> )
          msg = |Neighbor length mismatch for { <hash> } -> { <neighbor>-hash }|
        ).

        cl_abap_unit_assert=>assert_equals(
          act = zcl_geohash=>validate( <neighbor>-hash )
          exp = abap_true
          msg = |Neighbor invalid for { <hash> } -> { <neighbor>-hash }|
        ).

        cl_abap_unit_assert=>assert_differs(
          act = <neighbor>-hash
          exp = <hash>
          msg = |Neighbor equals self for { <hash> }|
        ).

        data(reverse_neighbors) = zcl_geohash=>neighbors( <neighbor>-hash ).

        if not line_exists( reverse_neighbors[ hash = <hash> ] ).
          cl_abap_unit_assert=>fail(
            msg = |Neighbor symmetry broken: { <hash> } <-> { <neighbor>-hash }|
          ).
        endif.

      endloop.

    endloop.

  endmethod.

  method encode_boundary_test.

    data: latitude_out_of_range      type zcl_geohash=>ty_tude,
          longitude_out_of_range     type zcl_geohash=>ty_tude,
          neg_latitude_out_of_range  type zcl_geohash=>ty_tude,
          neg_longitude_out_of_range type zcl_geohash=>ty_tude.

    latitude_out_of_range      = '90.000001'.
    longitude_out_of_range     = '180.000001'.
    neg_latitude_out_of_range  = '-90.000001'.
    neg_longitude_out_of_range = '-180.000001'.

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 )
      exp = 's0000000'
      msg = 'origin'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = 0 length = 12 )
      exp = 's00000000000'
      msg = 'origin, length 12'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 180 latitude = 90 )
      exp = 'zzzzzzzz'
      msg = 'east north corner'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = -180 latitude = -90 )
      exp = '00000000'
      msg = 'west south corner'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = longitude_out_of_range latitude = 0 )
      exp = ''
      msg = 'longitude out of range'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = latitude_out_of_range )
      exp = ''
      msg = 'latitude out of range'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = neg_longitude_out_of_range latitude = 0 )
      exp = ''
      msg = 'negative longitude out of range'
    ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_geohash=>encode( longitude = 0 latitude = neg_latitude_out_of_range )
      exp = ''
      msg = 'negative latitude out of range'
    ).

  endmethod.

  method decode_invalid_test.

    data: latitude  type zcl_geohash=>ty_tude,
          longitude type zcl_geohash=>ty_tude,
          zero      type zcl_geohash=>ty_tude.

    data(invalid_hashes) = value string_table(
      ( `aaaa` )
      ( `ics123` )
      ( `dj53wuppzfrxzz` )
      ( `#` )
      ( `` )
    ).

    loop at invalid_hashes assigning field-symbol(<hash>).

      latitude  = '12.345'.
      longitude = '56.789'.

      zcl_geohash=>decode(
        exporting
          geohash   = <hash>
        importing
          latitude  = latitude
          longitude = longitude
      ).

      cl_abap_unit_assert=>assert_equals(
        act = latitude
        exp = zero
        msg = 'latitude of invalid geohash' && <hash>
      ).

      cl_abap_unit_assert=>assert_equals(
        act = longitude
        exp = zero
        msg = 'longitude of invalid geohash' && <hash>
      ).

    endloop.

  endmethod.

endclass.
