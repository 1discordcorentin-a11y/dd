-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__meshsmoke.lua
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
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r17 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r17 > 0.0)
			r22 = (r19 > 0.0)
			r23 = mn(0.0, r14)
			r24 = r15
			r25 = r19
			r19 = r13
			r13 = r17
			if r20 then
				r17 = rsq(r15)
				r24 = r17
			end
			if r21 then
				r17 = rsq(r16)
				r16 = r17
			else
				r16 = 0
			end
			r17 = r16
			if (not r20) then
				r25 = 0
			end
			K[9] = r25
			if r22 then
				r25 = rsq(r18)
				r19 = r25
			end
			if (not r20) then
				r13 = 0
			end
			r25 = (r23 + (-0.0))
			r23 = clamp(r25, 0.0, 1.0)
			K[34] = r13
			if (not r21) then
				r17 = 0
			end
			K[18] = r17
			r13 = (r23 + r12)
			if r20 then
				r23 = (r24 * r4)
				K[34] = r23
			end
			if r20 then
				r23 = (r24 * r6)
				K[9] = r23
			end
			if r21 then
				r23 = (r17 * r2)
				K[13] = r23
			else
				K[13] = 0
			end
			if r21 then
				r23 = (r17 * r7)
				K[35] = r23
			else
				K[35] = 0
			end
			if r20 then
				r20 = (r24 * r9)
				K[32] = r20
			else
				K[32] = 0
			end
			if r21 then
				r21 = (r17 * r10)
				K[18] = r21
			end
			if r22 then
				r21 = (r19 * r5)
				r17 = r21
			else
				r17 = 0
			end
			K[26] = r17
			if r22 then
				r17 = (r19 * r8)
				K[27] = r17
			else
				K[27] = 0
			end
			if r22 then
				r17 = (r19 * r11)
				K[38] = r17
			else
				K[38] = 0
			end
			if (not r22) then
				K[26] = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = (r14 * 2.0)
			r17 = floor(r22)
			r22 = A.RandomAttr[3]
			r19 = A.RandomAttr[2]
			r21 = (r17 < 0.0)
			r20 = (r21 and 1.0 or 0.0)
			r21 = (r17 > 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = (r19 * 2.0)
			r24 = floor(r21)
			r21 = (r22 * 2.0)
			r23 = (r3 + 0)
			r12 = floor(r21)
			r21 = (r3 + (-0.10000000149011612))
			r25 = fma(r23, 7.3000002309679948, 0.23999999463558197)
			r18 = fma(r23, 7.3000002309679948, 0.23999999463558197)
			r16 = fma(r23, 7.3000002309679948, 0.23999999463558197)
			r23 = (r3 + (-0.18999999761581421))
			r15 = (r12 < 0.0)
			r26 = (r15 and 1.0 or 0.0)
			r15 = fma(5.4444447847796216, r21, 0.97000002861022949)
			r27 = (r12 > 0.0)
			r12 = (r27 and 1.0 or 0.0)
			r27 = fma(5.4444447847796216, r21, 0.97000002861022949)
			r28 = fma(5.4444447847796216, r21, 0.97000002861022949)
			r21 = (0.0 - r20)
			r20 = (r21 + r17)
			r21 = (r24 < 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = (r24 > 0.0)
			r24 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.30000001192092896))
			r29 = fma(3.0909079086683566, r23, 1.4600000381469727)
			r30 = fma(3.0909079086683566, r23, 1.4600000381469727)
			r31 = fma(3.0909079086683566, r23, 1.4600000381469727)
			r23 = (0.0 - r26)
			r26 = (r23 + r12)
			r12 = (r3 >= 0)
			r23 = (r12 and 1.0 or 0.0)
			r12 = (r14 + r19)
			r32 = (r19 + r22)
			r33 = (r14 + r22)
			r34 = fma(1.7142858115994217, r21, 1.7999999523162842)
			r35 = fma(1.7142858115994217, r21, 1.7999999523162842)
			r36 = fma(1.7142858115994217, r21, 1.7999999523162842)
			r21 = (r3 >= 0.10000000149011612)
			r37 = (r21 and 1.0 or 0.0)
			r21 = fma(r12, 0.5, (-0.5))
			r12 = fma(r23, (-0.23999999463558197), 0.23999999463558197)
			r38 = fma(r32, 0.5, (-0.5))
			r32 = fma(r33, 0.5, (-0.5))
			r33 = (r1 * (-0.018147329294294884))
			r39 = (0.0 - r17)
			r17 = (r39 + r24)
			r24 = fma(r23, (-0.23999999463558197), 0.23999999463558197)
			r39 = fma(r23, (-0.23999999463558197), 0.23999999463558197)
			r40 = (0.0 - r37)
			r41 = fma(r23, r40, r23)
			r23 = (r21 * 0)
			r21 = (r38 * 0)
			r38 = (r32 * 0)
			r32 = (r3 >= 0.18999999761581421)
			r40 = (r32 and 1.0 or 0.0)
			r32 = fma(r23, 2.0, 0)
			r23 = exp2(r33)
			r33 = fma(r21, 2.0, 0)
			r21 = fma(r38, 2.0, 0)
			r38 = fma(r25, r41, r24)
			r25 = (0.0 - r40)
			r24 = fma(r37, r25, r37)
			r37 = fma(r18, r41, r12)
			r18 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r42 = (r3 >= 0.30000001192092896)
			r43 = (r42 and 1.0 or 0.0)
			r42 = fma(r16, r41, r39)
			r16 = (r17 * 0)
			r17 = fma(r15, r24, r38)
			r15 = (0.0 - r43)
			r38 = fma(r40, r15, r40)
			r40 = fma(r23, (-80.000076294018072), 80.000076294018072)
			r23 = fma(r28, r24, r42)
			r28 = fma(r27, r24, r37)
			r37 = (r26 * 0)
			r26 = fma(r29, r38, r17)
			r29 = (r32 * r16)
			r17 = (r20 * 0)
			r20 = fma(r31, r38, r23)
			r31 = fma(r30, r38, r28)
			r30 = A.ScaleAttr[2]
			r28 = (r1 + D[2][4])
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = fma(r29, (-2.0), r32)
			r29 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r38 = A.LocalVecAttr[3]
			r23 = (r33 * r37)
			r24 = (r16 * r18)
			r16 = (0.0 - r3)
			r27 = fma(r43, r16, r43)
			r16 = (r37 * r12)
			r37 = fma(r23, (-2.0), r33)
			r23 = (r21 * r17)
			r33 = (r17 * r25)
			r17 = fma(r35, r27, r31)
			r31 = fma(r36, r27, r20)
			r20 = fma(r24, (-2.0), r18)
			r18 = fma(r23, (-2.0), r21)
			r21 = fma(r16, (-2.0), r12)
			r12 = fma(r33, (-2.0), r25)
			r25 = fma(r34, r27, r26)
			r27 = (r28 * (-0.13606150799780575))
			r26 = exp2(r27)
			r27 = fma((-10.603256139298898), r26, 10.603256139298898)
			r26 = (0.0 - r27)
			r27 = (r28 + r26)
			r26 = (r27 * 11.111114348895228)
			r27 = (r26 * 0.0010000000474974513)
			r26 = (r27 * 0)
			r34 = (r27 * (-1))
			r33 = (r27 * 0)
			r27 = (r28 * (-0.13606150799780575))
			r28 = exp2(r27)
			r27 = fma(r28, (-11.111114348895228), 11.111114348895228)
			r28 = (r34 * K[9])
			r16 = A.ScaleAttr[4]
			r23 = (r19 + (-0.5))
			r19 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r35 = (r14 + (-0.5))
			r14 = (r22 + (-0.5))
			r22 = (r34 * K[35])
			r43 = fma(r26, K[34], r28)
			r28 = (r34 * K[27])
			r34 = fma(r23, 0, r21)
			r21 = fma(r35, 6.2831854820251465, r20)
			r35 = fma(r14, 0, r12)
			r12 = fma(r26, K[13], r22)
			r22 = fma(r33, K[32], r43)
			r43 = fma(r26, K[26], r28)
			r26 = fma(r3, 3, r25)
			r25 = fma(r37, r40, r34)
			r37 = fma(r18, r40, r35)
			r18 = fma(r33, K[18], r12)
			r12 = fma(r27, r29, r22)
			r22 = A.EmtMat2Attr[4]
			r29 = fma(r33, K[38], r43)
			r33 = fma(r1, r40, r21)
			r21 = A.ScaleAttr[3]
			r40 = fma(r3, 3, r17)
			r17 = fma(r27, r32, r18)
			r32 = A.EmtMat1Attr[4]
			r18 = fma(r12, r16, r19)
			r12 = (r13 * r26)
			r26 = fma(r3, 3, r31)
			r31 = fma(r27, r38, r29)
			r38 = (r40 * r30)
			r30 = (r18 * r9)
			r9 = sin(r25)
			r40 = (r18 * r6)
			r6 = (r18 * r4)
			r18 = A.EmtMat0Attr[4]
			r4 = fma(r17, r16, r24)
			r17 = cos(r25)
			r25 = fma(r31, r16, r36)
			r31 = cos(r33)
			r16 = sin(r33)
			r33 = fma(r4, r10, r30)
			r10 = cos(r37)
			r30 = fma(r4, r7, r40)
			K[10] = sin(r37)
			r37 = fma(r4, r2, r6)
			r2 = (r26 * r21)
			r26 = fma(r25, r11, r33)
			r11 = fma(r25, r8, r30)
			r30 = fma(r25, r5, r37)
			K[11] = (r12 * D[3][2])
			r12 = (r17 * r31)
			r5 = (r17 * r16)
			r37 = (r16 * r9)
			r25 = (r9 * r31)
			K[12] = (r10 * r31)
			K[17] = (r17 * r10)
			K[16] = (r16 * r10)
			K[15] = (r10 * r9)
			K[14] = fma(K[10], r12, r37)
			K[19] = fma(K[10], r37, r12)
			r37 = (0.0 - r25)
			K[40] = fma(K[10], r5, r37)
			r37 = (0.0 - r5)
			K[22] = fma(K[10], r25, r37)
			K[23] = (r26 + r22)
			K[20] = (r11 + r32)
			K[21] = (r30 + r18)
			K[24] = (r38 * D[3][3])
			K[25] = (r2 * D[3][4])
			r2 = (0.0 - K[21])
			r38 = (r2 + W[17][1])
			r2 = (0.0 - K[20])
			r30 = (r2 + W[17][2])
			r2 = (0.0 - K[23])
			r18 = (r2 + W[17][3])
			r2 = (r38 * r38)
			r32 = fma(r30, r30, r2)
			r2 = fma(r18, r18, r32)
			r32 = rsq(r2)
			r2 = (r38 * r32)
			r38 = (r30 * r32)
			r30 = (r18 * r32)
			K[39] = (r2 * 0.10000000149011612)
			K[36] = (r38 * 0.10000000149011612)
			K[37] = (r30 * 0.10000000149011612)
			K[7] = (K[21] + K[39])
			K[8] = (K[20] + K[36])
			r30 = (0.0 - W[17][1])
			r38 = (K[7] + r30)
			r30 = (r38 * r38)
			r38 = (0.0 - W[17][2])
			r2 = (K[8] + r38)
			r38 = fma(r2, r2, r30)
			K[30] = (K[23] + K[37])
			r2 = (0.0 - W[17][3])
			r30 = (K[30] + r2)
			r2 = fma(r30, r30, r38)
			r38 = sqrt(r2)
			r2 = mn(r38, 1)
			K[28] = (r2 * 1)
			K[29] = (0.0 - K[7])
			K[31] = (0.0 - K[8])
			K[33] = (0.0 - K[30])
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
			r5 = (K[24] * r8)
			r8 = (K[11] * r6)
			r6 = (K[25] * r7)
			r7 = (0.0 - r5)
			r9 = (K[10] * r7)
			r7 = (K[12] * r5)
			r10 = (K[16] * r5)
			r11 = (0.0 * r5)
			r5 = fma(K[17], r8, r9)
			r9 = fma(K[14], r8, r7)
			r7 = fma(K[40], r8, r10)
			r10 = fma(0.0, r8, r11)
			r11 = fma(K[15], r6, r5)
			r5 = fma(K[22], r6, r9)
			r9 = fma(K[19], r6, r7)
			r7 = fma(0.0, r6, r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r5)
			r5 = (r10 * K[34])
			r6 = (r10 * K[9])
			r8 = (0.0 + r9)
			r9 = (r10 * K[32])
			r10 = fma(r11, K[13], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r11, K[35], r6)
			r6 = fma(r11, K[18], r9)
			r9 = fma(r8, K[26], r10)
			r10 = fma(r8, K[27], r7)
			r7 = fma(r8, K[38], r6)
			r6 = fma(K[21], r5, r9)
			r9 = fma(K[20], r5, r10)
			r10 = fma(K[23], r5, r7)
			r7 = (r6 + K[39])
			r6 = (r9 + K[36])
			r9 = (r10 + K[37])
			r10 = (K[29] + r7)
			r7 = (K[31] + r6)
			r6 = (K[33] + r9)
			r9 = fma(K[28], r10, K[7])
			r10 = fma(K[28], r7, K[8])
			r7 = fma(K[28], r6, K[30])
			r6 = (r9 * W[9][1])
			r5 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r10, W[9][2], r6)
			r6 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r10 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[8][3], r8)
			r8 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r5 + W[8][4])
			r2 = r6
			r4 = r8
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

