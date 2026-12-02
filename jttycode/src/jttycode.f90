program jttycode

! Provides examples of JTTY message packing, TBCC encoding and the
! resulting channel-symbol (tone) sequence, in the style of ft8code.
!
! Each frame: 34-bit payload -> +12-bit CRC -> tail-biting rate-1/2
! convolutional code (K=10) -> 46 4-FSK symbols, preceded by the
! 13-symbol sync vector is13.  59 symbols per frame, max 16 frames.

  use jtty_mod
  use jtty_fec
  use jtty_tbcc_code_profiles, only: JTTY_TBCC_PROFILE_1167_1545_80F

  character*80 umsg,msgsent,arg
  character*34 c32(MAX_FRAMES)
  integer payload(PAYLOAD_BITS)
  integer tone_symbols(TOTAL_K)
  integer itone(59*MAX_FRAMES)
  integer exchange_profile,iarg,nargs,nframes,nsym,nsps,i,ib,i1
  logical brief

  exchange_profile=JTTY_EXCHANGE_UNKNOWN
  brief=.false.
  nsps=384
  umsg=''
  nargs=iargc()
  do iarg=1,nargs
     call getarg(iarg,arg)
     if(index(arg,'--exchange-profile=').eq.1) then
        select case(trim(arg(20:)))
        case('unknown');      exchange_profile=JTTY_EXCHANGE_UNKNOWN
        case('field-day');    exchange_profile=JTTY_EXCHANGE_FIELD_DAY
        case('rtty-roundup'); exchange_profile=JTTY_EXCHANGE_RTTY
        case default
           print*,'Invalid exchange profile: use unknown, field-day, or rtty-roundup'
           stop 1
        end select
     else if(trim(arg).eq.'-s') then
        brief=.true.
     else if(index(arg,'--nsps=').eq.1) then
        read(arg(8:),*) nsps
     else
        umsg=arg
     endif
  enddo

  if(len_trim(umsg).eq.0) then
     print*
     print*,'Program jttycode: shows JTTY message packing, TBCC encoding'
     print*,'and the channel-symbol (tone) sequence for a message.'
     print*
     print*,'Usage: jttycode [options] "message"'
     print*,'  --exchange-profile=unknown|field-day|rtty-roundup'
     print*,'  --nsps=240|320|384|480   (only affects the length shown; default 384)'
     print*,'  -s                       symbols only, one line, comma separated'
     print*
     print*,'Example: jttycode "CQ G4AHN IO91"'
     go to 999
  endif

  call pack_jtty(umsg,c32,nframes,exchange_profile)
  if(nframes.lt.0) then
     print*,'Message exceeds JTTY encoding limits after exchange normalization'
     stop 1
  endif
  call unpack_jtty(c32,nframes,msgsent)
  do while(index(msgsent,'~').ne.0)
     i1=index(msgsent,'~')
     msgsent(i1:i1)=' '
  enddo

  nsym=0
  do i=1,nframes
     read(c32(i),'(34i1)') payload
     call tbcc_encode(payload,tone_symbols,JTTY_TBCC_PROFILE_1167_1545_80F)
     ib=(i-1)*59+1
     itone(ib:ib+12)=is13
     itone(ib+13:ib+58)=tone_symbols
     nsym=nsym+59
     if(.not.brief) then
        write(*,1000) i,c32(i)
1000    format(/'Frame',i3,'  payload (34 bits): ',a34)
        write(*,1002) itone(ib:ib+12)
1002    format('  Sync  (13):',13i2)
        write(*,1004) itone(ib+13:ib+58)
1004    format('  Data  (46):',23i2/13x,23i2)
     endif
  enddo

  if(brief) then
     write(*,'(*(i1,:,","))') itone(1:nsym)
  else
     write(*,1010) trim(umsg),trim(msgsent),nframes,nsym,nsps,               &
          nsym*nsps/12000.0
1010 format(/'Message:          ',a/'After pack/unpack: ',a/                  &
          'Frames:',i3,'   Channel symbols:',i5,'   nsps:',i4,               &
          '   Length:',f6.2,' s')
     write(*,'(/a)') 'All channel symbols (tones 0-3):'
     write(*,'(59i1)') itone(1:nsym)
  endif

999 end program jttycode
