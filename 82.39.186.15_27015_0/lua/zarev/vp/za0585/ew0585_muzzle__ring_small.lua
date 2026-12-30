-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_muzzle__ring_small.lua
local H = ...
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = (r4 * r4)
			r16 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r6, r6, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r11, r11, r13)
			r13 = sqrt(r15)
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r19 = A.ScaleAttr[1]
			r23 = r13
			r13 = r17
			r24 = r14
			if r20 then
				r14 = rsq(r15)
				r15 = r14
			else
				r15 = 0
			end
			K[27] = r15
			if r21 then
				r14 = rsq(r16)
				r16 = r14
			else
				r16 = 0
			end
			r14 = r16
			if (not r20) then
				r23 = 0
			end
			K[23] = r23
			if r22 then
				r23 = rsq(r17)
				r13 = r23
			end
			if (not r22) then
				r24 = 0
			end
			K[13] = r24
			if (not r21) then
				r14 = 0
			end
			K[11] = r14
			if r20 then
				r24 = (r15 * r2)
				K[23] = r24
			end
			if r20 then
				r24 = (r15 * r7)
				K[9] = r24
			else
				K[9] = 0
			end
			if r21 then
				r24 = (r14 * r5)
				K[26] = r24
			else
				K[26] = 0
			end
			if r21 then
				r24 = (r14 * r8)
				K[14] = r24
			else
				K[14] = 0
			end
			r24 = (r18 + r19)
			if r22 then
				r19 = (r13 * r4)
				K[28] = r19
			else
				K[28] = 0
			end
			if r22 then
				r19 = (r13 * r6)
				K[15] = r19
			else
				K[15] = 0
			end
			if r22 then
				r22 = (r13 * r9)
				K[13] = r22
			end
			if r20 then
				r20 = (r15 * r10)
				K[27] = r20
			end
			if r21 then
				r21 = (r14 * r11)
				K[11] = r21
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = (r3 + (-0.46000000834465027))
			r14 = (r3 >= 0.20000000298023224)
			r20 = (r14 and 1.0 or 0.0)
			r14 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r13 = A.RandomAttr[2]
			r19 = (r4 * r14)
			r4 = A.RandomAttr[3]
			r18 = (r9 * r14)
			r9 = fma(r2, r15, r19)
			r19 = (r12 + r13)
			r2 = fma(r5, r22, r9)
			r9 = fma(r19, 0.5, (-0.5))
			r19 = (r13 + r4)
			r5 = fma(r19, 0.5, (-0.5))
			r19 = (r6 * r14)
			r6 = fma(r7, r15, r19)
			r19 = fma(r10, r15, r18)
			r18 = fma(r11, r22, r19)
			r19 = fma(r8, r22, r6)
			r6 = (r12 + r4)
			r8 = fma(r6, 0.5, (-0.5))
			r6 = (r12 * 2.0)
			r22 = floor(r6)
			r6 = (r22 < 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (r22 > 0.0)
			r22 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 2.0)
			r15 = floor(r6)
			r6 = (0.0 - r11)
			r11 = (r6 + r22)
			r6 = (r3 + 0)
			r22 = (r3 + (-0.20000000298023224))
			r10 = fma(2.4499997131526512, r6, 0.56999999284744263)
			r7 = A.EmtMat2Attr[4]
			r14 = (r4 * 2.0)
			r23 = fma(r22, 1.5769233745054319, 1.059999942779541)
			r17 = floor(r14)
			r14 = fma(r22, 1.5769233745054319, 1.059999942779541)
			r16 = fma(r22, 1.5769233745054319, 1.059999942779541)
			r22 = fma(2.4499997131526512, r6, 0.56999999284744263)
			r25 = fma(2.4499997131526512, r6, 0.56999999284744263)
			r6 = (r15 < 0.0)
			r26 = (r6 and 1.0 or 0.0)
			r6 = (r15 > 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = A.EmtMat0Attr[4]
			r27 = fma(1.1851849562510179, r21, 1.4700000286102295)
			r28 = (r9 * 0)
			r9 = (0.0 - r26)
			r26 = (r9 + r15)
			r15 = (r17 < 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma(1.1851849562510179, r21, 1.4700000286102295)
			r29 = (r17 > 0.0)
			r17 = (r29 and 1.0 or 0.0)
			r29 = (r8 * 0.01745329238474369)
			r8 = (r5 * 0)
			r5 = fma(r28, 2.0, 0)
			r28 = A.EmtMat1Attr[4]
			r30 = fma(1.1851849562510179, r21, 1.4700000286102295)
			r21 = (0.0 - r9)
			r9 = (r21 + r17)
			r17 = (r3 >= 0)
			r21 = (r17 and 1.0 or 0.0)
			K[30] = (r18 + r7)
			r7 = fma(r29, 2.0, 0.052359879016876221)
			K[8] = (r2 + r6)
			r2 = fma(r21, (-0.56999999284744263), 0.56999999284744263)
			r6 = fma(r8, 2.0, 0)
			r8 = fma(r21, (-0.56999999284744263), 0.56999999284744263)
			r29 = fma(r21, (-0.56999999284744263), 0.56999999284744263)
			r18 = (0.0 - r20)
			r17 = fma(r21, r18, r21)
			K[25] = (r19 + r28)
			r28 = (r1 * (-0.058893721300315914))
			r1 = fma(r22, r17, r2)
			r22 = fma(r10, r17, r8)
			r8 = (r3 >= 0.46000000834465027)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = exp2(r28)
			r28 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r21 = (0.0 - r10)
			r18 = fma(r20, r21, r20)
			r20 = fma(r25, r17, r29)
			r17 = (r11 * 0)
			r11 = (r13 + (-0.5))
			r13 = fma(r14, r18, r1)
			r1 = fma(r23, r18, r22)
			r22 = (0.0 - r3)
			r23 = fma(r10, r22, r10)
			r10 = fma(r16, r18, r20)
			r16 = (r9 * 0)
			r9 = fma(r8, (-24.99998658896212), 24.99998658896212)
			r8 = fma(r23, r27, r1)
			r1 = (r26 * 0)
			r26 = fma(r23, r15, r13)
			r15 = fma(r23, r30, r10)
			r30 = fma(r3, 2.1099998950958252, r8)
			r8 = (r5 * r1)
			r10 = (r17 * r19)
			r23 = (r1 * r28)
			r1 = (r16 * r2)
			r13 = fma(r8, (-2.0), r5)
			r8 = fma(r10, (-2.0), r19)
			r10 = A.ScaleAttr[3]
			r19 = (r12 + (-0.5))
			r12 = fma(r23, (-2.0), r28)
			r23 = fma(r1, (-2.0), r2)
			r1 = A.ScaleAttr[2]
			r2 = (r4 + (-0.5))
			r4 = (r6 * r16)
			r16 = (r7 * r17)
			r17 = fma(r3, 2.1099998950958252, r26)
			r26 = fma(r2, 6.2831854820251465, r8)
			r8 = fma(r4, (-2.0), r6)
			r6 = fma(r16, (-2.0), r7)
			r16 = fma(r19, 0, r12)
			r19 = fma(r11, 0, r23)
			r23 = fma(r3, 2.1099998950958252, r15)
			r15 = fma(r6, r9, r26)
			r26 = fma(r13, r9, r16)
			r13 = fma(r8, r9, r19)
			r9 = (r24 * r30)
			r24 = (r17 * r1)
			K[12] = (r9 * D[3][2])
			r9 = cos(r13)
			r1 = sin(r13)
			r13 = cos(r15)
			r17 = (r23 * r10)
			r10 = sin(r26)
			K[10] = (r24 * D[3][3])
			r24 = cos(r26)
			K[7] = (r17 * D[3][4])
			K[29] = (r13 * r1)
			r17 = sin(r15)
			K[24] = (r13 * r10)
			r15 = (r10 * r9)
			r26 = (r10 * r1)
			r10 = (r24 * r9)
			K[22] = (r13 * r24)
			r23 = (r24 * r1)
			K[17] = (r13 * r9)
			K[20] = fma(r17, r10, r26)
			r9 = (0.0 - r23)
			K[21] = fma(r17, r15, r9)
			K[18] = fma(r17, r26, r10)
			r26 = (0.0 - r15)
			K[19] = fma(r17, r23, r26)
			K[16] = (0.0 - r17)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[12] * r6)
			r6 = (K[10] * r8)
			r8 = (K[7] * r7)
			r7 = (r6 * K[24])
			r9 = (r6 * K[16])
			r10 = (r6 * K[22])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[17], r9)
			r9 = fma(r5, K[20], r10)
			r10 = fma(0.0, r5, r11)
			r11 = fma(K[29], r8, r6)
			r6 = fma(r5, K[21], r7)
			r7 = fma(K[19], r8, r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r8, r10)
			r10 = fma(K[18], r8, r6)
			r8 = (r9 * K[13])
			r6 = (r9 * K[28])
			r5 = (r9 * K[15])
			r9 = (0.0 + r7)
			r7 = (0.0 + r10)
			r10 = (r11 + 1.0)
			r11 = fma(r9, K[23], r6)
			r6 = fma(r9, K[27], r8)
			r8 = fma(r9, K[9], r5)
			r5 = fma(r7, K[26], r11)
			r11 = fma(r7, K[11], r6)
			r6 = fma(r7, K[14], r8)
			r7 = fma(K[8], r10, r5)
			r5 = fma(K[30], r10, r11)
			r11 = fma(K[25], r10, r6)
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r8 = (r7 * W[8][1])
			r9 = (r7 * W[11][1])
			r7 = fma(r11, W[10][2], r10)
			r10 = fma(r11, W[9][2], r6)
			r6 = fma(r11, W[8][2], r8)
			r8 = fma(r11, W[11][2], r9)
			r11 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[8][3], r6)
			r6 = fma(r5, W[11][3], r8)
			r5 = (r11 + W[10][4])
			r11 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r10 = (r6 + W[11][4])
			r3 = r7
			r2 = r11
			r1 = r5
			r4 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

