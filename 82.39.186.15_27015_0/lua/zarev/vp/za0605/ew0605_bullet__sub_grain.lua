-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__sub_grain.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local imul = H.imul
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local touint = H.touint
local trunc = H.trunc
local u32 = H.u32
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r2 = (r1 * r5)
			r5 = (1.0 / r3)
			r3 = (r1 * 0.5)
			r7 = trunc(r3)
			r3 = toint(r7)
			r7 = (7.34548998 * r4)
			r8 = u32(r3)
			r9 = (i2f(1048575998) * r8)
			r8 = (r3 >= 4)
			r10 = A.RandomAttr[2]
			r11 = trunc(r9)
			r9 = mx(r11, 0.0)
			r11 = touint(r9)
			r9 = abs(((r8 and tobit(-1) or 0)))
			r8 = tobit(0 - r9)
			r12 = tobit(r8 + 1)
			r8 = imul(4, tobit(r11))
			r13 = tobit(0 - r8)
			r8 = tobit(r3 + r13)
			r13 = u32(r8)
			r8 = (i2f(1048575998) * r13)
			r13 = trunc(r8)
			r8 = mx(r13, 0.0)
			r13 = touint(r8)
			r8 = tobit(tobit(r11) + tobit(r13))
			r13 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			r14 = A.EmtMat2Attr[3]
			r15 = A.EmtMat2Attr[4]
			r16 = imul(4, r8)
			r17 = tobit(0 - r16)
			r16 = tobit(r3 + r17)
			r17 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r20 = (u32(r16) >= u32(4))
			r16 = A.EmtMat1Attr[1]
			r21 = A.EmtMat1Attr[2]
			r22 = A.EmtMat1Attr[3]
			r23 = A.EmtMat1Attr[4]
			r24 = tobit(0 - r8)
			r8 = tobit(r24 + ((r20 and tobit(-1) or 0)))
			r20 = A.EmtMat0Attr[1]
			r24 = A.EmtMat0Attr[2]
			r25 = A.EmtMat0Attr[3]
			r26 = A.EmtMat0Attr[4]
			r27 = (r17 * r13)
			r13 = imul(4, r8)
			r8 = floor(r7)
			r28 = tobit(r3 + r13)
			r13 = (r17 * r16)
			r16 = fma(r18, r11, r27)
			r27 = (r17 * r20)
			r20 = (true and r28 or tobit(-1))
			r28 = fma(r18, r21, r13)
			r21 = (0.0 - r8)
			r8 = (r7 + r21)
			r7 = fma(r18, r24, r27)
			r27 = (r1 * 4)
			r18 = (4 * r8)
			r8 = trunc(r18)
			r18 = toint(r8)
			r8 = imul(r12, r20)
			r12 = (r27 * r5)
			r5 = fma(r19, r22, r28)
			r22 = imul(r9, 3)
			r9 = tobit(r22 + r8)
			r8 = trunc(r12)
			r12 = toint(r8)
			K[15] = (r5 + r23)
			r23 = A.RandomAttr[3]
			r5 = imul(0, r9)
			r9 = imul(0, r18)
			r8 = tobit(r9 + r3)
			r9 = imul(0, r12)
			r12 = tobit(r9 + r5)
			r9 = fma(r19, r14, r16)
			r14 = fma(r19, r25, r7)
			r25 = imul(0, r8)
			r8 = tobit(r25 + r12)
			r25 = (r4 * 2.0)
			r12 = imul(1, r18)
			r18 = tobit(r12 + r8)
			r12 = floor(r25)
			r25 = u32(r18)
			r8 = (i2f(1048575998) * r25)
			r25 = (r12 < 0.0)
			r19 = (r25 and 1.0 or 0.0)
			r25 = (r12 > 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = trunc(r8)
			r8 = mx(r25, 0.0)
			r25 = touint(r8)
			r8 = (r23 * 2.0)
			r7 = (0.0 - r19)
			r19 = (r7 + r12)
			r12 = floor(r8)
			r8 = (r10 * 2.0)
			r7 = (r2 + (-0.20000000298023224))
			r16 = floor(r8)
			r8 = (r2 + 0)
			r5 = (r2 + (-0.6600000262260437))
			K[17] = (r9 + r15)
			r15 = fma(r7, (-0.78260868720161036), 0.79000002145767212)
			r9 = fma(r8, 3.9500000484287732, 0)
			r3 = fma(r7, (-0.78260868720161036), 0.79000002145767212)
			r7 = fma(r8, 3.9500000484287732, 0)
			r8 = fma((-1.2647060009435067), r5, 0.43000000715255737)
			r22 = imul(4, tobit(r25))
			r28 = fma((-1.2647060009435067), r5, 0.43000000715255737)
			r5 = (r16 < 0.0)
			r27 = (r5 and 1.0 or 0.0)
			r5 = (r10 + r23)
			r20 = (r16 > 0.0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = (r4 + r23)
			r24 = (r12 < 0.0)
			r21 = (r24 and 1.0 or 0.0)
			r24 = tobit(0 - r22)
			r22 = tobit(r18 + r24)
			r24 = (r12 > 0.0)
			r12 = (r24 and 1.0 or 0.0)
			r24 = (r4 + r10)
			r13 = fma(r5, 0.5, (-0.5))
			r5 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r27)
			r27 = (r20 + r16)
			r16 = (0.0 - r21)
			r21 = (r16 + r12)
			r16 = u32(r22)
			r22 = fma(r24, 0.5, (-0.5))
			r24 = (r13 * 0.034906584769487381)
			r13 = (r5 * 0.034906584769487381)
			K[13] = (r14 + r26)
			r26 = (r19 * 1)
			r19 = (r22 * 0.034906584769487381)
			r22 = fma(r24, 2.0, 0.15707963705062866)
			r24 = fma(r13, 2.0, 0.15707963705062866)
			r13 = (r2 >= 0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = fma(r19, 2.0, 0.15707963705062866)
			r19 = (i2f(1048575998) * r16)
			r16 = trunc(r19)
			r19 = mx(r16, 0.0)
			r16 = touint(r19)
			r19 = (r1 * (-0.014499555797527194))
			r1 = fma(r14, 0, 0)
			r5 = tobit(tobit(r25) + tobit(r16))
			r16 = exp2(r19)
			r19 = (r2 >= 0.20000000298023224)
			r25 = (r19 and 1.0 or 0.0)
			r19 = fma(r14, 0, 0)
			r12 = (r21 * 1)
			r21 = (r27 * 1)
			r27 = (0.0 - r25)
			r20 = fma(r14, r27, r14)
			r27 = fma(r16, (-100.00009536752259), 100.00009536752259)
			r16 = (r2 >= 0.6600000262260437)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r2 >= 1)
			r2 = (r16 and 1.0 or 0.0)
			r16 = imul(4, r5)
			r17 = fma(r9, r20, r19)
			r9 = fma(r7, r20, r1)
			r7 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r19 = (0.0 - r14)
			r11 = fma(r25, r19, r25)
			r25 = (r22 * r12)
			r19 = (0.0 - r2)
			r29 = fma(r14, r19, r14)
			r19 = tobit(0 - r16)
			r16 = tobit(r18 + r19)
			r19 = fma(r3, r11, r9)
			r3 = fma(r15, r11, r17)
			r11 = (r13 * r21)
			r15 = fma(r25, (-2.0), r22)
			r22 = (u32(r16) >= u32(4))
			r16 = fma(r28, r29, r19)
			r28 = fma(r8, r29, r3)
			r29 = (r24 * r26)
			r3 = tobit(0 - r5)
			r5 = tobit(r3 + ((r22 and tobit(-1) or 0)))
			r22 = fma(r11, (-2.0), r13)
			r11 = (r21 * r7)
			r21 = (r12 * r1)
			r12 = fma(r29, (-2.0), r24)
			r29 = (0.0 - W[17][1])
			r24 = (K[13] + r29)
			r29 = (0.0 - W[17][2])
			r13 = (K[15] + r29)
			r29 = fma(r11, (-2.0), r7)
			r7 = imul(4, r5)
			r5 = A.ScaleAttr[2]
			r11 = (r24 * r24)
			r24 = (r26 * r20)
			r26 = fma(r2, 0, r28)
			r28 = fma(r21, (-2.0), r1)
			r1 = tobit(r18 + r7)
			r7 = fma(r13, r13, r11)
			r11 = (r4 + (-0.5))
			r4 = fma(r24, (-2.0), r20)
			r24 = (r23 + (-0.5))
			r23 = (true and r1 or tobit(-1))
			r1 = (r10 + (-0.5))
			r10 = fma(r2, 0, r16)
			r2 = fma(r11, 6.2831854820251465, r29)
			r29 = (r6 * r26)
			r26 = (0.0 - W[17][3])
			r6 = (K[17] + r26)
			r26 = fma(r24, 6.2831854820251465, r4)
			r24 = fma(r1, 6.2831854820251465, r28)
			K[7] = (r29 * D[3][2])
			r29 = (r10 * r5)
			r10 = fma(r6, r6, r7)
			r7 = fma(r12, r27, r26)
			r26 = fma(r22, r27, r2)
			r22 = fma(r15, r27, r24)
			r24 = sqrt(r10)
			K[12] = (r29 * D[3][3])
			r29 = band(r23, 3)
			r23 = cos(r7)
			r10 = sin(r7)
			r7 = sin(r26)
			r15 = cos(r26)
			r26 = mn(r24, 2)
			r27 = sin(r22)
			K[10] = (r24 > 2)
			r2 = cos(r22)
			r22 = tobit(r29 + tobit(-1))
			K[11] = (r26 * 0.5)
			K[14] = (r23 * r15)
			r26 = (r22 >= 0)
			r22 = (r26 and 0.0 or 1.40129846E-45)
			r26 = (r15 * r27)
			r29 = (r15 * r2)
			r15 = (r7 * r2)
			K[19] = (r23 * r7)
			r12 = (r7 * r27)
			K[8] = (r23 * r2)
			r2 = (0.0 - r26)
			K[20] = fma(r10, r15, r2)
			K[9] = fma(r10, r29, r12)
			r12 = r29
			r29 = r22
			K[18] = K[19]
			if K[10] then
				r12 = 10
			end
			r22 = r12
			if K[10] then
				r15 = (1.0 / r12)
				r22 = r15
			end
			if K[10] then
				r15 = mx(r24, 10)
				r29 = r15
			end
			K[16] = (0.0 - r10)
			if K[10] then
				r10 = (r29 * r22)
				K[18] = r10
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[7] * r5)
			r5 = (K[12] * r8)
			r8 = (r5 * K[14])
			r7 = (r5 * K[16])
			r6 = (r5 * K[19])
			r5 = fma(r9, K[9], r8)
			r8 = fma(r9, K[8], r7)
			r7 = fma(r9, K[20], r6)
			r9 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = (r9 * W[12][1])
			r6 = (r9 * W[13][1])
			r10 = fma(r8, W[12][2], r5)
			r5 = (r9 * W[14][1])
			r9 = fma(r8, W[13][2], r6)
			r6 = (0.0 + r7)
			r7 = fma(r8, W[14][2], r5)
			r8 = fma(r6, W[12][3], r10)
			r10 = fma(r6, W[13][3], r9)
			r9 = (r10 + W[13][4])
			r10 = fma(r6, W[14][3], r7)
			r6 = (r8 + W[12][4])
			r8 = fma(r9, K[11], K[15])
			r7 = r8
			if K[10] then
				r8 = fma(r9, K[18], K[15])
				r7 = r8
			end
			r8 = (r10 + W[14][4])
			r10 = fma(r6, K[11], K[13])
			r9 = r10
			if K[10] then
				r10 = fma(r6, K[18], K[13])
				r9 = r10
			end
			r10 = fma(r8, K[11], K[17])
			r6 = r10
			if K[10] then
				r10 = fma(r8, K[18], K[17])
				r6 = r10
			end
			r10 = (r9 * W[11][1])
			r8 = (r9 * W[8][1])
			r5 = fma(r7, W[11][2], r10)
			r10 = (r9 * W[10][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r7, W[8][2], r8)
			r8 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r11)
			r7 = fma(r6, W[10][3], r8)
			r8 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r9)
			r9 = (r8 + W[11][4])
			r8 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r4 = r7
			r1 = r8
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

