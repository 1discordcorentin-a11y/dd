-- oink.industries
-- lua source: lua/zarev/vp/za0088/ew0088_impact__meshsmoke.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r15)
			r15 = A.RandomAttr[1]
			r16 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r17 = fma(r11, r11, r13)
			r13 = sqrt(r16)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r13 > 0.0)
			r13 = (r18 > 0.0)
			r21 = mn(0.0, r15)
			r22 = r18
			if r19 then
				r18 = rsq(r14)
				r14 = r18
			else
				r14 = 0
			end
			r18 = r14
			if (not r19) then
				r18 = 0
			end
			K[8] = r18
			if r20 then
				r14 = rsq(r16)
				r16 = r14
			else
				r16 = 0
			end
			r14 = r16
			if r13 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if (not r19) then
				r22 = 0
			end
			r17 = (r21 + (-0.0))
			r21 = clamp(r17, 0.0, 1.0)
			K[24] = r22
			if (not r20) then
				r14 = 0
			end
			K[15] = r14
			if (not r13) then
				r16 = 0
			end
			K[38] = r16
			r22 = (r21 + r12)
			if r19 then
				r21 = (r18 * r4)
				K[24] = r21
			end
			if r19 then
				r21 = (r18 * r6)
				K[39] = r21
			else
				K[39] = 0
			end
			if r20 then
				r21 = (r14 * r2)
				K[35] = r21
			else
				K[35] = 0
			end
			if r20 then
				r21 = (r14 * r7)
				K[11] = r21
			else
				K[11] = 0
			end
			if r13 then
				r21 = (r16 * r5)
				r12 = r21
			else
				r12 = 0
			end
			K[40] = r12
			if r13 then
				r12 = (r16 * r8)
				K[26] = r12
			else
				K[26] = 0
			end
			if r19 then
				r19 = (r18 * r9)
				K[8] = r19
			end
			if r20 then
				r20 = (r14 * r10)
				K[15] = r20
			end
			if r13 then
				r20 = (r16 * r11)
				K[38] = r20
			end
			if (not r13) then
				K[40] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r20 = (r15 * 2.0)
			r16 = floor(r20)
			r20 = A.RandomAttr[2]
			r14 = (r3 + 0)
			r19 = (r16 < 0.0)
			r18 = (r19 and 1.0 or 0.0)
			r19 = (r16 > 0.0)
			r16 = (r19 and 1.0 or 0.0)
			r19 = (r20 * 2.0)
			r12 = floor(r19)
			r19 = (r13 * 2.0)
			r21 = floor(r19)
			r19 = fma(r14, 7.3000002309679948, 0.23999999463558197)
			r17 = fma(r14, 7.3000002309679948, 0.23999999463558197)
			r23 = fma(r14, 7.3000002309679948, 0.23999999463558197)
			r14 = (r3 + (-0.18999999761581421))
			r24 = (r3 + (-0.10000000149011612))
			r25 = (r21 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(3.0909079086683566, r14, 1.4600000381469727)
			r27 = (r21 > 0.0)
			r21 = (r27 and 1.0 or 0.0)
			r27 = fma(3.0909079086683566, r14, 1.4600000381469727)
			r28 = fma(3.0909079086683566, r14, 1.4600000381469727)
			r14 = (0.0 - r18)
			r18 = (r14 + r16)
			r14 = (r12 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.30000001192092896))
			r29 = fma(5.4444447847796216, r24, 0.97000002861022949)
			r30 = fma(5.4444447847796216, r24, 0.97000002861022949)
			r31 = fma(5.4444447847796216, r24, 0.97000002861022949)
			r24 = (0.0 - r26)
			r26 = (r24 + r21)
			r24 = (r3 >= 0)
			r21 = (r24 and 1.0 or 0.0)
			r24 = (r15 + r20)
			r32 = (r20 + r13)
			r33 = (r15 + r13)
			r34 = fma(1.7142858115994217, r14, 1.7999999523162842)
			r35 = fma(1.7142858115994217, r14, 1.7999999523162842)
			r36 = fma(1.7142858115994217, r14, 1.7999999523162842)
			r14 = (r3 >= 0.10000000149011612)
			r37 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, 0.5, (-0.5))
			r24 = fma(r21, (-0.23999999463558197), 0.23999999463558197)
			r38 = fma(r32, 0.5, (-0.5))
			r32 = fma(r33, 0.5, (-0.5))
			r33 = (r1 * (-0.018147329294294884))
			r39 = (0.0 - r16)
			r16 = (r39 + r12)
			r12 = fma(r21, (-0.23999999463558197), 0.23999999463558197)
			r39 = fma(r21, (-0.23999999463558197), 0.23999999463558197)
			r40 = (0.0 - r37)
			r41 = fma(r21, r40, r21)
			r21 = (r14 * 0)
			r14 = (r38 * 0)
			r38 = (r32 * 0)
			r32 = (r3 >= 0.18999999761581421)
			r40 = (r32 and 1.0 or 0.0)
			r32 = fma(r21, 2.0, 0)
			r21 = exp2(r33)
			r33 = fma(r14, 2.0, 0)
			r14 = fma(r38, 2.0, 0)
			r38 = fma(r19, r41, r12)
			r19 = fma(r17, r41, r24)
			r17 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r42 = (0.0 - r40)
			r43 = fma(r37, r42, r37)
			r42 = (r3 >= 0.30000001192092896)
			r37 = (r42 and 1.0 or 0.0)
			r42 = (r16 * 0)
			r16 = fma(r23, r41, r39)
			r41 = (r26 * 0)
			r26 = fma(r29, r43, r38)
			r38 = (0.0 - r37)
			r29 = fma(r40, r38, r40)
			r40 = fma(r21, (-80.000076294018072), 80.000076294018072)
			r21 = fma(r31, r43, r16)
			r16 = fma(r30, r43, r19)
			r30 = (r18 * 0)
			r18 = fma(r25, r29, r26)
			r26 = (r32 * r42)
			r25 = fma(r28, r29, r21)
			r28 = fma(r27, r29, r16)
			r16 = A.ScaleAttr[2]
			r29 = (r1 + D[2][4])
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = fma(r26, (-2.0), r32)
			r26 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r21 = (r33 * r41)
			r19 = (r42 * r17)
			r42 = (r41 * r24)
			r41 = (0.0 - r3)
			r43 = fma(r37, r41, r37)
			r41 = fma(r21, (-2.0), r33)
			r33 = (r14 * r30)
			r21 = fma(r19, (-2.0), r17)
			r17 = (r30 * r12)
			r30 = fma(r35, r43, r28)
			r28 = fma(r36, r43, r25)
			r25 = fma(r33, (-2.0), r14)
			r14 = fma(r42, (-2.0), r24)
			r24 = fma(r17, (-2.0), r12)
			r12 = fma(r34, r43, r18)
			r43 = (r29 * (-0.13606150799780575))
			r18 = exp2(r43)
			r43 = fma((-10.603256139298898), r18, 10.603256139298898)
			r18 = (0.0 - r43)
			r43 = (r29 + r18)
			r18 = (r43 * 11.111114348895228)
			r43 = (r18 * 0.0010000000474974513)
			r18 = (r43 * 0)
			r34 = (r43 * (-1))
			r17 = (r43 * 0)
			r43 = (r29 * (-0.13606150799780575))
			r29 = exp2(r43)
			r43 = fma(r29, (-11.111114348895228), 11.111114348895228)
			r29 = (r13 + (-0.5))
			r13 = A.ScaleAttr[4]
			r42 = (r34 * K[39])
			r33 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r19 = (r20 + (-0.5))
			r20 = (r15 + (-0.5))
			r15 = fma(r29, 0, r24)
			r24 = (r34 * K[11])
			r29 = (r34 * K[26])
			r34 = fma(r18, K[24], r42)
			r42 = fma(r19, 0, r14)
			r14 = fma(r20, 6.2831854820251465, r21)
			r20 = fma(r25, r40, r15)
			r25 = fma(r18, K[35], r24)
			r24 = fma(r18, K[40], r29)
			r18 = fma(r17, K[8], r34)
			r34 = fma(r41, r40, r42)
			r41 = fma(r1, r40, r14)
			r40 = A.ScaleAttr[3]
			r14 = fma(r3, 3, r30)
			r30 = fma(r17, K[15], r25)
			r25 = fma(r17, K[38], r24)
			r17 = fma(r43, r26, r18)
			r26 = A.EmtMat2Attr[4]
			r18 = fma(r3, 3, r12)
			r12 = (r14 * r16)
			r16 = sin(r34)
			r14 = fma(r43, r32, r30)
			r32 = A.EmtMat1Attr[4]
			r30 = fma(r17, r13, r33)
			r17 = cos(r34)
			r34 = fma(r3, 3, r28)
			r28 = fma(r43, r27, r25)
			r25 = cos(r41)
			r27 = fma(r14, r13, r36)
			r14 = sin(r41)
			r41 = (r30 * r6)
			r6 = A.EmtMat0Attr[4]
			r36 = (r30 * r9)
			r9 = (r30 * r4)
			r30 = (r22 * r18)
			r22 = fma(r28, r13, r35)
			r13 = cos(r20)
			r35 = fma(r27, r10, r36)
			K[10] = sin(r20)
			r20 = fma(r27, r7, r41)
			r7 = fma(r27, r2, r9)
			r27 = (r34 * r40)
			r40 = (r17 * r25)
			r34 = (r14 * r16)
			r9 = (r17 * r14)
			r2 = (r16 * r25)
			r41 = fma(r22, r11, r35)
			r11 = fma(r22, r8, r20)
			r20 = fma(r22, r5, r7)
			K[13] = (r30 * D[3][2])
			K[12] = (r14 * r13)
			K[17] = (r17 * r13)
			K[16] = (r13 * r16)
			K[32] = fma(K[10], r40, r34)
			K[14] = (r13 * r25)
			K[18] = fma(K[10], r34, r40)
			r34 = (0.0 - r2)
			K[29] = fma(K[10], r9, r34)
			r34 = (0.0 - r9)
			K[21] = fma(K[10], r2, r34)
			K[22] = (r41 + r26)
			K[19] = (r11 + r32)
			K[20] = (r20 + r6)
			K[23] = (r12 * D[3][3])
			K[33] = (r27 * D[3][4])
			r27 = (0.0 - K[20])
			r12 = (r27 + W[17][1])
			r27 = (0.0 - K[19])
			r6 = (r27 + W[17][2])
			r27 = (0.0 - K[22])
			r20 = (r27 + W[17][3])
			r27 = (r12 * r12)
			r32 = fma(r6, r6, r27)
			r27 = fma(r20, r20, r32)
			r32 = rsq(r27)
			r27 = (r12 * r32)
			r12 = (r6 * r32)
			r6 = (r20 * r32)
			K[31] = (r27 * 0.10000000149011612)
			K[36] = (r12 * 0.10000000149011612)
			K[37] = (r6 * 0.10000000149011612)
			K[7] = (K[20] + K[31])
			K[9] = (K[19] + K[36])
			r6 = (0.0 - W[17][1])
			r12 = (K[7] + r6)
			r6 = (0.0 - W[17][2])
			r27 = (K[9] + r6)
			r6 = (r12 * r12)
			r12 = fma(r27, r27, r6)
			K[25] = (K[22] + K[37])
			r6 = (0.0 - W[17][3])
			r27 = (K[25] + r6)
			r6 = fma(r27, r27, r12)
			r12 = sqrt(r6)
			r6 = mn(r12, 1)
			K[27] = (r6 * 1)
			K[28] = (0.0 - K[7])
			K[30] = (0.0 - K[9])
			K[34] = (0.0 - K[25])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[33] * r7)
			r7 = (K[23] * r8)
			r8 = (K[13] * r6)
			r6 = (0.0 - r7)
			r9 = (K[10] * r6)
			r6 = (K[14] * r7)
			r10 = fma(K[17], r8, r9)
			r9 = (K[12] * r7)
			r11 = fma(K[32], r8, r6)
			r6 = (0.0 * r7)
			r7 = fma(K[16], r5, r10)
			r10 = fma(K[29], r8, r9)
			r9 = fma(K[21], r5, r11)
			r11 = fma(0.0, r8, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[18], r5, r10)
			r10 = (0.0 + r9)
			r9 = fma(0.0, r5, r11)
			r11 = (r6 * K[24])
			r5 = (r6 * K[39])
			r8 = (0.0 + r7)
			r7 = (r6 * K[8])
			r6 = fma(r10, K[35], r11)
			r11 = fma(r10, K[11], r5)
			r5 = (r9 + 1.0)
			r9 = fma(r8, K[40], r6)
			r6 = fma(r8, K[26], r11)
			r11 = fma(r10, K[15], r7)
			r10 = fma(K[20], r5, r9)
			r9 = fma(K[19], r5, r6)
			r6 = fma(r8, K[38], r11)
			r11 = (r10 + K[31])
			r10 = (r9 + K[36])
			r9 = fma(K[22], r5, r6)
			r6 = (K[28] + r11)
			r11 = (K[30] + r10)
			r10 = (r9 + K[37])
			r9 = fma(K[27], r6, K[7])
			r6 = fma(K[27], r11, K[9])
			r11 = (K[34] + r10)
			r10 = (r9 * W[9][1])
			r5 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r7 = (r9 * W[8][1])
			r9 = fma(K[27], r11, K[25])
			r11 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[10][2], r8)
			r8 = fma(r6, W[8][2], r7)
			r7 = fma(r9, W[9][3], r11)
			r11 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[10][3], r5)
			r5 = fma(r9, W[8][3], r8)
			r8 = (r7 + W[9][4])
			r7 = (r11 + W[11][4])
			r11 = (r10 + W[10][4])
			r10 = (r5 + W[8][4])
			r2 = r10
			r4 = r8
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

