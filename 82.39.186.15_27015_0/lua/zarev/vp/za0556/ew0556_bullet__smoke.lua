-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__smoke.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r5 * 2.0)
			r9 = floor(r7)
			r7 = (r8 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.15000000596046448))
			r11 = (0.0 - r10)
			r10 = (r11 + r8)
			r8 = (r3 + (-0.27000001072883606))
			r11 = fma(2.0606665984524648, r7, 0.72532999515533447)
			r12 = fma(2.0606665984524648, r7, 0.72532999515533447)
			r7 = (r3 + (-0.44999998807907104))
			r13 = (r2 * 2.0)
			r14 = (r3 + 0)
			r15 = floor(r13)
			r13 = fma(1.0760560330090563, r8, 0.9726099967956543)
			r16 = fma(1.0760560330090563, r8, 0.9726099967956543)
			r8 = (r3 + (-0.64999997615814209))
			r17 = fma(0.49454989996849896, r7, 1.1663000583648682)
			r18 = fma(0.49454989996849896, r7, 1.1663000583648682)
			r7 = fma(3.1021999080101685, r14, 0.25999999046325684)
			r19 = fma(3.1021999080101685, r14, 0.25999999046325684)
			r14 = (r9 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = fma(0.27082850109996109, r8, 1.2652100324630737)
			r22 = (r3 >= 0.15000000596046448)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.27082850109996109, r8, 1.2652100324630737)
			r8 = (0.0 - r20)
			r20 = (r8 + r9)
			r9 = fma(r21, (-0.25999999046325684), 0.25999999046325684)
			r8 = (r15 < 0.0)
			r24 = (r8 and 1.0 or 0.0)
			r8 = fma(r21, (-0.25999999046325684), 0.25999999046325684)
			r25 = (r15 > 0.0)
			r15 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r23)
			r26 = fma(r21, r25, r21)
			r25 = (r4 + r5)
			r21 = (r4 + r2)
			r27 = (r5 + r2)
			r28 = fma(r7, r26, r8)
			r7 = (0.0 - r24)
			r24 = (r7 + r15)
			r15 = fma(r25, 0.5, (-0.5))
			r25 = fma(r21, 0.5, (-0.5))
			r21 = fma(r27, 0.5, (-0.5))
			r27 = (r3 >= 0.27000001072883606)
			r7 = (r27 and 1.0 or 0.0)
			r27 = (r1 * (-0.029146317580716615))
			r1 = (r15 * 0)
			r15 = (r25 * 0.01745329238474369)
			r25 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r19, r26, r9)
			r9 = (0.0 - r7)
			r19 = fma(r23, r9, r23)
			r9 = (r20 * 0)
			r20 = fma(r1, 2.0, 0)
			r1 = (r10 * 1)
			r10 = exp2(r27)
			r27 = fma(r12, r19, r30)
			r12 = fma(r15, 2.0, (-0.01745329238474369))
			r15 = (r20 * r9)
			r30 = (r3 >= 0.64999997615814209)
			r23 = (r30 and 1.0 or 0.0)
			r30 = (r24 * 0)
			r24 = (r21 * 0)
			r21 = fma(r11, r19, r28)
			r11 = (r3 >= 0.44999998807907104)
			r28 = (r11 and 1.0 or 0.0)
			r11 = fma(r15, (-2.0), r20)
			r15 = (r12 * r1)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = fma(r24, 2.0, 0)
			r24 = (0.0 - r28)
			r19 = fma(r7, r24, r7)
			r7 = (0.0 - r23)
			r24 = fma(r28, r7, r28)
			r7 = (r9 * r25)
			r9 = (r30 * r8)
			r28 = (r1 * r29)
			r1 = (0.0 - r3)
			r26 = fma(r23, r1, r23)
			r23 = fma(r16, r19, r27)
			r27 = fma(r13, r19, r21)
			r21 = fma(r7, (-2.0), r25)
			r25 = A.ScaleAttr[2]
			r7 = fma(r9, (-2.0), r8)
			r9 = fma(r28, (-2.0), r29)
			r28 = (r4 + (-0.5))
			r4 = fma(r18, r24, r23)
			r23 = (r20 * r30)
			r30 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r17, r24, r27)
			r17 = fma(r22, r26, r4)
			r22 = fma(r10, (-50.000047683761295), 50.000047683761295)
			r10 = fma(r28, 0, r21)
			r21 = fma(r23, (-2.0), r20)
			r23 = fma(r30, 0, r7)
			r7 = fma(r15, (-2.0), r12)
			r12 = fma(r5, 6.2831854820251465, r9)
			r9 = fma(r14, r26, r2)
			r14 = fma(r3, 1.3600000143051147, r17)
			r17 = fma(r11, r22, r10)
			r11 = fma(r21, r22, r23)
			r23 = fma(r7, r22, r12)
			r7 = fma(r3, 1.3600000143051147, r9)
			r3 = (r14 * r25)
			r25 = sin(r17)
			r14 = (r6 * r7)
			r6 = cos(r17)
			r17 = sin(r11)
			K[7] = (r3 * D[3][3])
			r3 = cos(r11)
			K[9] = (r14 * D[3][2])
			r14 = cos(r23)
			r11 = sin(r23)
			r23 = (r25 * r17)
			r7 = (r6 * r3)
			K[16] = (r14 * r6)
			K[20] = (r14 * r3)
			K[18] = (0.0 - r11)
			K[17] = fma(r11, r7, r23)
			r7 = (r6 * r17)
			r17 = (r25 * r3)
			K[14] = (r14 * r25)
			r25 = (0.0 - r7)
			K[10] = fma(r11, r17, r25)
			r11 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r7 = A.EmtMat2Attr[1]
			r14 = A.EmtMat2Attr[2]
			r3 = A.EmtMat2Attr[3]
			r6 = A.EmtMat2Attr[4]
			r23 = A.EmtMat0Attr[1]
			r9 = A.EmtMat0Attr[2]
			r12 = A.EmtMat0Attr[3]
			r22 = A.EmtMat0Attr[4]
			r21 = A.EmtMat1Attr[1]
			r10 = A.EmtMat1Attr[2]
			r26 = A.EmtMat1Attr[3]
			K[22] = A.EmtMat1Attr[4]
			r2 = A.LocalDiffAttr[1]
			r5 = A.LocalDiffAttr[2]
			r15 = A.LocalDiffAttr[3]
			r30 = (r7 * r11)
			r20 = (r23 * r11)
			r28 = (r21 * r11)
			r11 = fma(r14, r17, r30)
			r30 = fma(r9, r17, r20)
			r20 = (r2 * r7)
			r7 = (r2 * r21)
			r21 = (r2 * r23)
			r23 = fma(r10, r17, r28)
			r17 = fma(r12, r25, r30)
			r30 = fma(r5, r14, r20)
			r20 = fma(r5, r10, r7)
			r7 = fma(r5, r9, r21)
			r9 = fma(r26, r25, r23)
			r23 = fma(r3, r25, r11)
			K[15] = (r17 + r22)
			r22 = fma(r15, r3, r30)
			r30 = fma(r15, r26, r20)
			K[19] = fma(r15, r12, r7)
			K[11] = (r9 + K[22])
			K[21] = (r23 + r6)
			K[13] = (0.0 + r22)
			K[8] = (0.0 + r30)
			K[12] = (0.0 + K[19])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r3 = 1
			r4 = 0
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
			r9 = (K[7] * r8)
			r8 = (K[9] * r5)
			r5 = (r9 * K[18])
			r7 = (r9 * K[16])
			r6 = fma(r8, K[20], r5)
			r5 = (r9 * K[14])
			r9 = fma(r8, K[17], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[10], r5)
			r8 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r5 = (r7 * W[13][1])
			r10 = (0.0 + r6)
			r6 = (r7 * W[14][1])
			r7 = fma(r8, W[12][2], r9)
			r9 = fma(r8, W[13][2], r5)
			r5 = fma(r10, W[12][3], r7)
			r7 = fma(r8, W[14][2], r6)
			r8 = fma(r10, W[13][3], r9)
			r9 = (r5 + W[12][4])
			r5 = fma(r10, W[14][3], r7)
			r10 = (r8 + W[13][4])
			r8 = (r9 * r9)
			r7 = (r5 + W[14][4])
			r5 = fma(r10, r10, r8)
			r8 = fma(r7, r7, r5)
			r5 = sqrt(r8)
			r6 = (r5 > 0.0)
			r5 = (K[15] + r9)
			r11 = (K[11] + r10)
			r12 = (K[21] + r7)
			r13 = K[22]
			r14 = K[19]
			r15 = r5
			r16 = r11
			r17 = r12
			if r6 then
				r6 = (K[12] * K[12])
				r18 = rsq(r8)
				r8 = (K[13] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[8], K[8], r6)
				r6 = fma(r8, r8, r20)
				r20 = (r9 * r18)
				r9 = sqrt(r6)
				r21 = (r10 * r18)
				r10 = (r7 * r18)
				r7 = r9
				if r19 then
					r13 = K[12]
				end
				r18 = r13
				if r19 then
					r14 = r8
				end
				r13 = (r9 > 0.0)
				r9 = r14
				if r19 then
					r7 = K[8]
				end
				r14 = r7
				if (not r19) then
					r19 = (K[12] * K[12])
					r7 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[8], K[8], r19)
					r19 = fma(r8, r8, r24)
					r24 = rsq(r19)
					r19 = (r7 * r7)
					r7 = (K[12] * r24)
					r25 = fma(r22, r22, r19)
					r19 = (K[8] * r24)
					r22 = fma(r23, r23, r25)
					r25 = (r8 * r24)
					r24 = sqrt(r22)
					r22 = (r19 * r24)
					r19 = (r7 * r24)
					r7 = (r25 * r24)
					r18 = r19
					r14 = r22
					r9 = r7
				end
				if r13 then
					r13 = rsq(r6)
					r6 = (K[12] * r13)
					r7 = (K[8] * r13)
					r22 = (r8 * r13)
					r8 = (r18 * 0.5)
					r18 = (r6 * r20)
					r6 = fma(r7, r21, r18)
					r18 = fma(r22, r10, r6)
					r22 = (r14 * 0.5)
					r14 = (r9 * 0.5)
					r9 = fma(r18, r8, r5)
					r8 = fma(r18, r22, r11)
					r11 = fma(r18, r14, r12)
					r15 = r9
					r16 = r8
					r17 = r11
				end
			end
			r11 = (r15 * W[0][1])
			r8 = (r15 * W[1][1])
			r9 = (r15 * W[2][1])
			r18 = (r15 * W[9][1])
			r12 = (r15 * W[8][1])
			r14 = fma(r16, W[0][2], r11)
			r11 = fma(r16, W[1][2], r8)
			r8 = fma(r16, W[2][2], r9)
			r9 = (r15 * W[3][1])
			r22 = fma(r16, W[8][2], r12)
			r12 = fma(r17, W[0][3], r14)
			r14 = fma(r17, W[1][3], r11)
			r11 = fma(r17, W[2][3], r8)
			r8 = fma(r16, W[3][2], r9)
			r9 = fma(r17, W[8][3], r22)
			r22 = (r12 + W[0][4])
			r12 = (r14 + W[1][4])
			r14 = (r11 + W[2][4])
			r11 = fma(r17, W[3][3], r8)
			r8 = (r22 * W[7][1])
			r5 = (r22 * W[6][1])
			r22 = (r14 + 0.30000001192092896)
			r14 = (r11 + W[3][4])
			r11 = fma(r12, W[7][2], r8)
			r8 = fma(r12, W[6][2], r5)
			r12 = (r15 * W[11][1])
			r15 = fma(r16, W[9][2], r18)
			r18 = fma(r22, W[7][3], r11)
			r11 = fma(r22, W[6][3], r8)
			r22 = fma(r16, W[11][2], r12)
			r16 = fma(r17, W[9][3], r15)
			r15 = fma(r14, W[7][4], r18)
			r18 = fma(r14, W[6][4], r11)
			r14 = (1.0 / r15)
			r15 = (r16 + W[9][4])
			r16 = fma(r17, W[11][3], r22)
			r17 = (r9 + W[8][4])
			r9 = (r18 * r14)
			r18 = (r16 + W[11][4])
			r16 = (r9 * r18)
			r2 = r17
			r4 = r15
			r1 = r16
			r3 = r18
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

