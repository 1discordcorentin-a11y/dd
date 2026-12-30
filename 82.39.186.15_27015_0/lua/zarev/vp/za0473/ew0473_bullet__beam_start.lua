-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__beam_start.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r4 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[2]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = A.ScaleAttr[1]
			r13 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r13)
			r13 = sqrt(r11)
			r14 = fma(r8, r8, r9)
			r9 = sqrt(r14)
			r15 = mn(0.0, r10)
			r10 = (r15 + (-0.0))
			r15 = clamp(r10, 0.0, 1.0)
			r10 = (r13 > 0.0)
			r16 = (r9 > 0.0)
			r9 = (r15 + r12)
			r15 = r12
			r12 = r13
			if r10 then
				r13 = rsq(r11)
				r11 = r13
			else
				r11 = 0
			end
			r13 = r11
			if (not r10) then
				r15 = 0
			end
			r11 = r15
			if r16 then
				r15 = rsq(r14)
				r12 = r15
			end
			if (not r10) then
				r13 = 0
			end
			r15 = r13
			if r10 then
				r14 = (r13 * r7)
				r11 = r14
			end
			if r10 then
				r14 = (r13 * r5)
				r17 = r14
			else
				r17 = 0
			end
			if r10 then
				r10 = (r13 * r4)
				r15 = r10
			end
			if r16 then
				r10 = (r12 * r8)
				r13 = r10
			else
				r13 = 0
			end
			if r16 then
				r10 = (r12 * r6)
				r14 = r10
			else
				r14 = 0
			end
			if r16 then
				r16 = (r12 * r2)
				r12 = r16
			else
				r12 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.EmtMat2Attr[1]
			r10 = A.EmtMat0Attr[1]
			r18 = (r1 + D[2][4])
			r19 = A.EmtMat1Attr[1]
			r20 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = (r1 < 0.0010000000474974513)
			r24 = (r18 * r18)
			r25 = (r1 * r1)
			r26 = (r24 * 0)
			r24 = (r25 * 0)
			r25 = (r26 * 0.5)
			r27 = (r25 * (-1))
			r25 = (r26 * 0.5)
			r28 = (r25 * 0)
			r25 = (r26 * 0.5)
			r26 = (r25 * 0)
			r25 = fma(r18, r20, r26)
			r26 = fma(r18, r21, r27)
			r27 = fma(r18, r22, r28)
			r18 = (r24 * 0.5)
			r28 = (r18 * (-1))
			r18 = (r24 * 0.5)
			r29 = (r18 * 0)
			r18 = (r24 * 0.5)
			r24 = (r18 * 0)
			r18 = fma(r1, r21, r28)
			r28 = fma(r1, r22, r29)
			r29 = fma(r1, r20, r24)
			r1 = r29
			r29 = r18
			r18 = r28
			if r23 then
				r23 = (r20 * r20)
				r28 = fma(r21, r21, r23)
				r23 = fma(r22, r22, r28)
				r28 = rsq(r23)
				r23 = (r28 * r20)
				r20 = (r28 * r21)
				r21 = (r28 * r22)
				r28 = fma(r23, (-0.0010000000474974513), r25)
				r23 = fma(r20, (-0.0010000000474974513), r26)
				r20 = fma(r21, (-0.0010000000474974513), r27)
				r1 = r28
				r29 = r23
				r18 = r20
			end
			r20 = (0.0 - r1)
			r1 = (r25 + r20)
			r20 = (0.0 - r29)
			r29 = (r26 + r20)
			r20 = (r1 * r10)
			r23 = (0.0 - r18)
			r18 = (r27 + r23)
			r23 = (r1 * r19)
			r28 = (r1 * r16)
			r1 = fma(r29, r4, r20)
			r20 = fma(r29, r5, r23)
			r23 = fma(r29, r7, r28)
			r29 = fma(r18, r2, r1)
			r1 = fma(r18, r6, r20)
			r20 = fma(r18, r8, r23)
			r18 = (0.0 + r29)
			r29 = (0.0 + r1)
			r1 = (0.0 + r20)
			r20 = (r18 * r18)
			r23 = fma(r29, r29, r20)
			r20 = (r3 + 0)
			r28 = fma(r1, r1, r23)
			r23 = sqrt(r28)
			r28 = (r3 + (-0.15999999642372131))
			r21 = fma(r20, 3.7499994877725729, 1.7200000286102295)
			r22 = fma(r20, 1.2313750847736393, 0.20000000298023224)
			r24 = fma(0.44149978194634987, r28, 0.39702001214027405)
			r30 = fma(r20, 1.2313750847736393, 0.20000000298023224)
			r20 = fma(1.8333334989017844, r28, 2.3199999332427979)
			r31 = fma(0.44149978194634987, r28, 0.39702001214027405)
			r28 = (r3 + (-0.2800000011920929))
			r32 = (r23 < 0.0010000000474974513)
			r23 = (r3 >= 0)
			r33 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.15999999642372131)
			r34 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.38999998569488525))
			r35 = fma(r33, (-1.7200000286102295), 1.7200000286102295)
			r36 = fma(r33, (-0.20000000298023224), 0.20000000298023224)
			r37 = (0.0 - r34)
			r38 = fma(r33, r37, r33)
			r37 = fma(0, r28, 0.44999998807907104)
			r39 = fma(0, r28, 2.5399999618530273)
			r40 = fma(0, r28, 0.44999998807907104)
			r28 = fma(r33, (-0.20000000298023224), 0.20000000298023224)
			r33 = fma((-1.8888887509151797), r23, 0.44999998807907104)
			r41 = (r3 >= 0.2800000011920929)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma((-1.8888887509151797), r23, 0.44999998807907104)
			r43 = fma(r21, r38, r35)
			r35 = fma(r22, r38, r36)
			r36 = fma(0, r23, 2.5399999618530273)
			r23 = fma(r30, r38, r28)
			r28 = (r3 >= 0.38999998569488525)
			r38 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r42)
			r30 = fma(r34, r28, r34)
			r34 = (r3 >= 0.56999999284744263)
			r28 = (r34 and 1.0 or 0.0)
			r34 = r18
			r18 = r1
			r1 = r29
			if r32 then
				r32 = (r25 * r16)
				r29 = (r25 * r19)
				r22 = (r25 * r10)
				r21 = fma(r26, r7, r32)
				r32 = fma(r26, r5, r29)
				r29 = fma(r26, r4, r22)
				r22 = fma(r27, r8, r21)
				r21 = fma(r27, r6, r32)
				r32 = fma(r27, r2, r29)
				r29 = (0.0 + r22)
				r22 = (0.0 + r21)
				r21 = (0.0 + r32)
				r34 = r21
				r18 = r29
				r1 = r22
			end
			r22 = (r34 * r34)
			r29 = (r18 * r17)
			r21 = (r1 * r11)
			r32 = (r3 + (-0.56999999284744263))
			r44 = (0.0 - r38)
			r45 = fma(r42, r44, r42)
			r42 = fma(r31, r30, r35)
			r31 = fma(r1, r1, r22)
			r22 = fma(r24, r30, r23)
			r24 = fma(r20, r30, r43)
			r30 = (r29 == r21)
			r29 = (0.0 - r28)
			r21 = fma(r38, r29, r38)
			r29 = fma(r32, (-0.25581394784704559), 0.10999999940395355)
			r38 = fma(r18, r18, r31)
			r31 = fma(r32, 0, 2.5399999618530273)
			r20 = rsq(r38)
			r38 = fma(r32, (-0.25581394784704559), 0.10999999940395355)
			r32 = fma(r40, r45, r42)
			r40 = fma(r37, r45, r22)
			r22 = fma(r39, r45, r24)
			r45 = A.ScaleAttr[4]
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r42 = r11
			r43 = r17
			r23 = r15
			if r30 then
				r35 = fma(r13, 0.0010000000474974513, r11)
				r42 = r35
			end
			K[10] = (r20 * r1)
			if r30 then
				r1 = fma(r14, 0.0010000000474974513, r17)
				r43 = r1
			end
			if r30 then
				r30 = fma(r12, 0.0010000000474974513, r15)
				r23 = r30
			end
			K[12] = (r20 * r18)
			r18 = fma(r36, r21, r22)
			r22 = A.ScaleAttr[2]
			r36 = (0.0 - r42)
			r30 = (K[10] * r36)
			K[16] = (r20 * r34)
			r20 = (0.0 - r3)
			r34 = fma(r28, r20, r28)
			r28 = (0.0 - r23)
			r20 = (K[12] * r28)
			r28 = fma(r33, r21, r40)
			r33 = fma(r41, r21, r32)
			r32 = (0.0 - r43)
			r41 = (0.0 - r30)
			r30 = fma(K[12], r32, r41)
			r32 = (0.0 - r43)
			r43 = (K[16] * r32)
			r32 = (0.0 - r42)
			r42 = (0.0 - r20)
			r20 = fma(K[16], r32, r42)
			r32 = fma(r31, r34, r18)
			r31 = A.ScaleAttr[3]
			r18 = fma(r29, r34, r28)
			r28 = (r30 * r30)
			r29 = fma(r38, r34, r33)
			r33 = (0.0 - r23)
			r23 = (0.0 - r43)
			r43 = fma(K[10], r33, r23)
			r23 = fma(r3, 2.5399999618530273, r32)
			r32 = fma(r25, r45, r24)
			r24 = fma(r20, r20, r28)
			r28 = fma(r3, 0, r18)
			r18 = fma(r3, 0, r29)
			r3 = fma(r26, r45, r39)
			r26 = (r23 * r22)
			r22 = (r32 * r19)
			r19 = fma(r43, r43, r24)
			r24 = (r9 * r28)
			r28 = rsq(r19)
			r19 = (r32 * r10)
			K[9] = (r26 * D[3][3])
			r26 = (r32 * r16)
			r16 = fma(r27, r45, r37)
			r45 = fma(r3, r5, r22)
			K[13] = (r24 * D[3][2])
			r24 = fma(r3, r4, r19)
			r19 = (r18 * r31)
			r31 = fma(r3, r7, r26)
			r3 = fma(r16, r6, r45)
			K[15] = (r43 * r28)
			K[21] = (r19 * D[3][4])
			K[19] = (r30 * r28)
			K[20] = (r20 * r28)
			r28 = fma(r16, r2, r24)
			r24 = (K[10] * K[15])
			r2 = (K[12] * K[19])
			r20 = (0.0 - r24)
			K[17] = fma(K[12], K[20], r20)
			r20 = (K[16] * K[20])
			K[18] = (r28 + D[4][4])
			r28 = (0.0 - r2)
			K[14] = fma(K[16], K[15], r28)
			r28 = fma(r16, r8, r31)
			r31 = (0.0 - r20)
			K[7] = fma(K[10], K[19], r31)
			K[8] = (r3 + D[5][4])
			K[11] = (r28 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-2.0999999046325684), r6)
			r6 = (K[9] * r5)
			r5 = (K[13] * r8)
			r8 = (r6 * K[16])
			r9 = (K[21] * r7)
			r7 = (r6 * K[10])
			r10 = fma(r5, K[19], r8)
			r8 = (r6 * K[12])
			r6 = fma(r5, K[20], r7)
			r7 = fma(r9, K[17], r10)
			r10 = fma(r5, K[15], r8)
			r5 = fma(r9, K[14], r6)
			r6 = (K[18] + r7)
			r7 = fma(r9, K[7], r10)
			r9 = (K[8] + r5)
			r5 = (0.0 + r6)
			r6 = (K[11] + r7)
			r7 = (0.0 + r9)
			r9 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r8 = (0.0 + r6)
			r6 = (r5 * W[2][1])
			r11 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r12 = (r5 * W[9][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r7, W[2][2], r6)
			r6 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r9)
			r9 = fma(r7, W[3][2], r10)
			r10 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r13)
			r13 = fma(r8, W[2][3], r14)
			r14 = (r6 + W[0][4])
			r6 = (r11 + W[1][4])
			r11 = fma(r8, W[3][3], r9)
			r9 = fma(r8, W[9][3], r10)
			r10 = fma(r8, W[8][3], r12)
			r12 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r11 + W[3][4])
			r11 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r10 = (r12 + 0)
			r3 = r9
			r2 = r11
			r11 = fma(r6, W[7][2], r13)
			r13 = fma(r6, W[6][2], r15)
			r15 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r13)
			r10 = (r5 * W[11][1])
			r5 = fma(r14, W[7][4], r15)
			r15 = fma(r14, W[6][4], r11)
			r14 = (1.0 / r5)
			r5 = fma(r7, W[11][2], r10)
			r7 = fma(r8, W[11][3], r5)
			r8 = (r15 * r14)
			r14 = (r7 + W[11][4])
			r4 = r14
			r7 = (r8 * r14)
			r1 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

