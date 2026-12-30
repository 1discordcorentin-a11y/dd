-- oink.industries
-- lua source: lua/zarev/vp/za0315/ew0315_ground__aurafire01.lua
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = (r2 * r2)
			r13 = (r5 * r5)
			r14 = (r4 * r4)
			r15 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r10, r10, r15)
			r15 = fma(r11, r11, r12)
			r12 = sqrt(r14)
			r16 = fma(r9, r9, r13)
			r13 = A.RandomAttr[1]
			r17 = sqrt(r15)
			r18 = sqrt(r16)
			r19 = (r12 > 0.0)
			r20 = (r17 > 0.0)
			r21 = (r18 > 0.0)
			r18 = A.ScaleAttr[1]
			r22 = mn(0.0, r13)
			r23 = r12
			r12 = r16
			r24 = r17
			if r19 then
				r17 = rsq(r14)
				r14 = r17
			else
				r14 = 0
			end
			r17 = r14
			if (not r19) then
				r17 = 0
			end
			K[34] = r17
			if r20 then
				r14 = rsq(r15)
				r23 = r14
			end
			r14 = r23
			if r21 then
				r23 = rsq(r16)
				r12 = r23
			end
			r23 = (r22 + (-0.0))
			r22 = clamp(r23, 0.0, 1.0)
			if (not r20) then
				r14 = 0
			end
			K[22] = r14
			if (not r20) then
				r24 = 0
			end
			K[20] = r24
			if r19 then
				r24 = (r17 * r2)
				K[26] = r24
			else
				K[26] = 0
			end
			if r19 then
				r24 = (r17 * r7)
				K[17] = r24
			else
				K[17] = 0
			end
			if r20 then
				r24 = (r14 * r5)
				K[24] = r24
			else
				K[24] = 0
			end
			if r20 then
				r24 = (r14 * r8)
				K[20] = r24
			end
			r24 = (r22 + r18)
			if r21 then
				r22 = (r12 * r4)
				K[18] = r22
			else
				K[18] = 0
			end
			if r21 then
				r22 = (r12 * r6)
				K[14] = r22
			else
				K[14] = 0
			end
			if r21 then
				r21 = (r12 * r9)
				K[23] = r21
			else
				K[23] = 0
			end
			if r19 then
				r19 = (r17 * r10)
				K[34] = r19
			end
			if r20 then
				r20 = (r14 * r11)
				K[22] = r20
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r19 = (r13 + r20)
			r17 = (r20 + r14)
			r21 = (r13 + r14)
			r12 = fma(r19, 0.5, (-0.5))
			r19 = fma(r17, 0.5, (-0.5))
			r17 = fma(r21, 0.5, (-0.5))
			r21 = (r13 * 2.0)
			r22 = floor(r21)
			r21 = (r1 * (-0.074000599547213899))
			r18 = (r22 < 0.0)
			r23 = (r18 and 1.0 or 0.0)
			r18 = (r22 > 0.0)
			r22 = (r18 and 1.0 or 0.0)
			r18 = (r20 * 2.0)
			r16 = floor(r18)
			r18 = (r3 + 0)
			r15 = (r14 * 2.0)
			r25 = (r3 + (-0.17000000178813934))
			r26 = floor(r15)
			r15 = fma(r18, 5.5294113419047735, 0.37000000476837158)
			r27 = fma(r18, 5.5294113419047735, 0.37000000476837158)
			r28 = fma(r18, 5.5294113419047735, 0.37000000476837158)
			r18 = (r3 + (-0.34000000357627869))
			r29 = (0.0 - r23)
			r23 = (r29 + r22)
			r29 = (r3 + (-0.5899999737739563))
			r22 = fma(1.058823910963985, r25, 1.309999942779541)
			r30 = fma(1.058823910963985, r25, 1.309999942779541)
			r31 = fma(1.058823910963985, r25, 1.309999942779541)
			r25 = (r16 < 0.0)
			r32 = (r25 and 1.0 or 0.0)
			r25 = fma(r18, 0.40000014305116449, 1.4900000095367432)
			r33 = (r16 > 0.0)
			r16 = (r33 and 1.0 or 0.0)
			r33 = fma(r18, 0.40000014305116449, 1.4900000095367432)
			r34 = fma(r18, 0.40000014305116449, 1.4900000095367432)
			r18 = (r3 >= 0)
			r35 = (r18 and 1.0 or 0.0)
			r18 = fma(0.26829270065575284, r29, 1.5900000333786011)
			r36 = (r3 >= 0.17000000178813934)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(0.26829270065575284, r29, 1.5900000333786011)
			r38 = fma(0.26829270065575284, r29, 1.5900000333786011)
			r29 = (0.0 - r32)
			r32 = (r29 + r16)
			r29 = (r26 < 0.0)
			r16 = (r29 and 1.0 or 0.0)
			r29 = (r12 * 0)
			r12 = (r26 > 0.0)
			r26 = (r12 and 1.0 or 0.0)
			r12 = fma(r35, (-0.37000000476837158), 0.37000000476837158)
			r39 = (r19 * 0)
			r19 = (r17 * 0)
			r17 = fma(r35, (-0.37000000476837158), 0.37000000476837158)
			r40 = fma(r35, (-0.37000000476837158), 0.37000000476837158)
			r41 = (0.0 - r37)
			r42 = fma(r35, r41, r35)
			r41 = (0.0 - r16)
			r16 = (r41 + r26)
			r26 = fma(r29, 2.0, 0)
			r29 = fma(r39, 2.0, (-0.10471975803375244))
			r39 = exp2(r21)
			r21 = fma(r19, 2.0, 0)
			r19 = fma(r15, r42, r17)
			r15 = fma(r27, r42, r40)
			r27 = A.InitRotateAttr[1]
			r40 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r41 = (r3 >= 0.34000000357627869)
			r35 = (r41 and 1.0 or 0.0)
			r41 = fma(r28, r42, r12)
			r28 = (r32 * 0)
			r32 = (r16 * 0)
			r16 = (0.0 - r35)
			r12 = fma(r37, r16, r37)
			r37 = (r23 * 0)
			r23 = A.ScaleAttr[4]
			r16 = (r3 >= 0.5899999737739563)
			r42 = (r16 and 1.0 or 0.0)
			r16 = fma(r39, (-19.999995231629555), 19.999995231629555)
			r39 = (r26 * r28)
			r43 = (r29 * r32)
			r44 = fma(r22, r12, r19)
			r22 = A.ScaleAttr[3]
			r19 = (0.0 - r42)
			r45 = fma(r35, r19, r35)
			r35 = fma(r30, r12, r15)
			r15 = A.ScaleAttr[2]
			r30 = fma(r31, r12, r41)
			r12 = fma(r39, (-2.0), r26)
			r26 = fma(r43, (-2.0), r29)
			r43 = (r3 >= 1)
			r3 = (r43 and 1.0 or 0.0)
			r43 = fma(r25, r45, r44)
			r25 = fma(r33, r45, r35)
			r35 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r44 = A.LocalVecAttr[3]
			r29 = fma(r34, r45, r30)
			r30 = A.LocalPosAttr[1]
			r45 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r39 = (r1 + D[2][4])
			r1 = (r32 * r40)
			r32 = (r28 * r27)
			r28 = (0.0 - r3)
			r41 = fma(r42, r28, r42)
			r28 = (r21 * r37)
			r42 = (r37 * r17)
			r37 = fma(r1, (-2.0), r40)
			r40 = fma(r32, (-2.0), r27)
			r27 = fma(r36, r41, r25)
			r36 = fma(r28, (-2.0), r21)
			r21 = fma(r18, r41, r43)
			r43 = fma(r38, r41, r29)
			r41 = fma(r42, (-2.0), r17)
			r17 = (r13 + (-0.5))
			r13 = (r14 + (-0.5))
			r14 = (r20 + (-0.5))
			r20 = (r39 * (-0.15200313166341733))
			r42 = exp2(r20)
			r20 = fma((-9.4912190572137671), r42, 9.4912190572137671)
			r42 = (0.0 - r20)
			r20 = (r39 + r42)
			r42 = (r20 * 9.9999976158147774)
			r20 = (r42 * 0)
			r42 = (r20 * 0)
			r29 = (r20 * (-1))
			r38 = (r20 * 0)
			r20 = (r39 * (-0.15200313166341733))
			r39 = exp2(r20)
			r20 = fma(r39, (-9.9999976158147774), 9.9999976158147774)
			r39 = fma(r13, 0.87266463041305542, r41)
			r13 = fma(r14, 6.2831854820251465, r37)
			r37 = fma(r20, r35, r42)
			r42 = fma(r17, 0.87266463041305542, r40)
			r17 = fma(r20, r33, r29)
			r29 = fma(r20, r44, r38)
			r38 = fma(r36, r16, r39)
			r36 = fma(r26, r16, r13)
			r13 = fma(r3, 1.7000000476837158, r21)
			r21 = fma(r37, r23, r30)
			r37 = fma(r12, r16, r42)
			r16 = fma(r17, r23, r45)
			r17 = fma(r29, r23, r34)
			r29 = (r24 * r13)
			r24 = cos(r36)
			r13 = sin(r36)
			r36 = (r21 * r6)
			r6 = cos(r38)
			r23 = fma(r3, 1.7000000476837158, r27)
			r27 = sin(r38)
			r38 = (r21 * r9)
			r9 = (r21 * r4)
			r4 = fma(r3, 1.7000000476837158, r43)
			K[8] = sin(r37)
			r43 = fma(r16, r7, r36)
			K[11] = (r29 * D[3][2])
			r29 = (r23 * r15)
			r23 = fma(r16, r10, r38)
			r38 = cos(r37)
			r37 = fma(r16, r2, r9)
			r16 = (r4 * r22)
			r22 = fma(r17, r8, r43)
			K[19] = (r29 * D[3][3])
			r29 = (r6 * r13)
			r43 = (r24 * r27)
			r8 = fma(r17, r5, r37)
			r5 = (r24 * r6)
			r37 = (r27 * r13)
			K[28] = (r16 * D[3][4])
			r16 = (0.0 - r43)
			K[27] = fma(K[8], r29, r16)
			K[25] = (r6 * r38)
			K[32] = (r27 * r38)
			K[31] = (r24 * r38)
			K[30] = (r13 * r38)
			K[29] = fma(K[8], r37, r5)
			K[7] = (r8 + D[4][4])
			K[33] = fma(K[8], r5, r37)
			r5 = fma(r17, r11, r23)
			K[21] = (r22 + D[5][4])
			r22 = (0.0 - W[17][1])
			r17 = (K[7] + r22)
			r22 = (0.0 - r29)
			K[9] = fma(K[8], r43, r22)
			r43 = (0.0 - W[17][2])
			r22 = (K[21] + r43)
			r43 = (r17 * r17)
			K[16] = (r5 + D[6][4])
			r5 = fma(r22, r22, r43)
			r43 = (0.0 - W[17][3])
			r22 = (K[16] + r43)
			r43 = fma(r22, r22, r5)
			r5 = sqrt(r43)
			r43 = mn(r5, 3)
			K[12] = (r43 * 0.33333333333333331)
			K[15] = (0.0 - K[7])
			K[13] = (0.0 - K[21])
			K[10] = (0.0 - K[16])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r6)
			r6 = (K[19] * r8)
			r8 = (r6 * K[27])
			r9 = (K[28] * r7)
			r7 = (r6 * K[25])
			r10 = fma(r5, K[29], r8)
			r8 = (r6 * K[33])
			r11 = fma(r5, K[32], r7)
			r7 = fma(K[30], r9, r10)
			r10 = fma(r5, K[9], r8)
			r8 = (0.0 - r9)
			r12 = fma(K[8], r8, r11)
			r11 = (0.0 + r7)
			r7 = (0.0 * r6)
			r6 = fma(K[31], r9, r10)
			r10 = (0.0 + r12)
			r12 = (r11 * K[18])
			r8 = fma(0.0, r5, r7)
			r7 = (r11 * K[14])
			r5 = (0.0 + r6)
			r6 = fma(r10, K[26], r12)
			r12 = fma(0.0, r9, r8)
			r9 = (r11 * K[23])
			r11 = fma(r10, K[17], r7)
			r7 = fma(r5, K[24], r6)
			r6 = (r12 + 1.0)
			r12 = fma(r10, K[34], r9)
			r10 = fma(r5, K[20], r11)
			r11 = fma(K[7], r6, r7)
			r7 = fma(r5, K[22], r12)
			r12 = fma(K[21], r6, r10)
			r10 = (K[15] + r11)
			r11 = fma(K[16], r6, r7)
			r7 = (K[13] + r12)
			r12 = fma(K[12], r10, K[7])
			r10 = (K[10] + r11)
			r11 = fma(K[12], r7, K[21])
			r7 = (r12 * W[0][1])
			r6 = (r12 * W[1][1])
			r5 = fma(K[12], r10, K[16])
			r10 = (r12 * W[2][1])
			r9 = (r12 * W[9][1])
			r8 = (r12 * W[8][1])
			r13 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r6)
			r6 = (r12 * W[3][1])
			r14 = fma(r11, W[2][2], r10)
			r10 = fma(r11, W[9][2], r9)
			r9 = fma(r11, W[8][2], r8)
			r8 = fma(r5, W[0][3], r13)
			r13 = fma(r5, W[1][3], r7)
			r7 = fma(r11, W[3][2], r6)
			r6 = fma(r5, W[2][3], r14)
			r14 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[8][3], r9)
			r9 = (r8 + W[0][4])
			r8 = (r13 + W[1][4])
			r13 = fma(r5, W[3][3], r7)
			r7 = (r6 + W[2][4])
			r6 = (r9 * W[7][1])
			r15 = (r9 * W[6][1])
			r9 = (r13 + W[3][4])
			r13 = (r7 + 0.20000000298023224)
			r7 = fma(r8, W[7][2], r6)
			r6 = fma(r8, W[6][2], r15)
			r15 = (r12 * W[11][1])
			r12 = fma(r13, W[7][3], r7)
			r7 = fma(r13, W[6][3], r6)
			r13 = fma(r11, W[11][2], r15)
			r11 = (r14 + W[9][4])
			r14 = fma(r9, W[7][4], r12)
			r12 = fma(r9, W[6][4], r7)
			r7 = (1.0 / r14)
			r14 = fma(r5, W[11][3], r13)
			r13 = (r14 + W[11][4])
			r14 = (r10 + W[8][4])
			r10 = (r12 * r7)
			r7 = (r10 * r13)
			r2 = r14
			r3 = r11
			r1 = r7
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

