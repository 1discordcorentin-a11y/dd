-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_muzzle__muzzle_copy1.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[25] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[25] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r11 * 2.0)
			r10 = (r7 < 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r7 > 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = floor(r5)
			r5 = (0.0 - r12)
			r12 = (r5 + r7)
			r7 = (r3 + (-0.070000000298023224))
			r5 = (r3 + (-0.28999999165534973))
			r9 = (r3 + (-0.64999997615814209))
			r6 = (r2 * 2.0)
			r13 = fma(1.6666664735034575, r7, 1.190000057220459)
			r14 = floor(r6)
			r6 = fma(1.6666664735034575, r7, 1.190000057220459)
			r15 = fma(1.6666664735034575, r7, 1.190000057220459)
			r7 = (r3 + (-0.9100000262260437))
			r16 = (r10 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.80000001192092896))
			r18 = fma(0.47222212334105568, r5, 1.4700000286102295)
			r19 = fma(0.47222212334105568, r5, 1.4700000286102295)
			r20 = (r10 > 0.0)
			r10 = (r20 and 1.0 or 0.0)
			r20 = fma(2.0000013245480477, r7, 1.9900000095367432)
			r21 = fma(2.0000013245480477, r7, 1.9900000095367432)
			r22 = fma(2.0000013245480477, r7, 1.9900000095367432)
			r7 = fma(0.47222212334105568, r5, 1.4700000286102295)
			r5 = fma(1.133332777023448, r9, 1.6399999856948853)
			r23 = fma(1.133332777023448, r9, 1.6399999856948853)
			r24 = fma(1.133332777023448, r9, 1.6399999856948853)
			r9 = fma(1.6363640304438811, r16, 1.809999942779541)
			r25 = fma(1.6363640304438811, r16, 1.809999942779541)
			r26 = fma(1.6363640304438811, r16, 1.809999942779541)
			r16 = (0.0 - r17)
			r17 = (r16 + r10)
			r10 = (r4 + r11)
			r16 = (r11 + r2)
			r27 = (r4 + r2)
			r28 = (r3 + 0)
			r29 = fma(r10, 0.5, (-0.5))
			r10 = fma(r16, 0.5, (-0.5))
			r16 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 2.7142865201648365, 1)
			r30 = fma(r28, 2.7142865201648365, 1)
			r31 = fma(r28, 2.7142865201648365, 1)
			r28 = (r3 + (-0.15999999642372131))
			r32 = (r14 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r29 * 0)
			r29 = (r14 > 0.0)
			r14 = (r29 and 1.0 or 0.0)
			r29 = (r10 * 0)
			r10 = (r16 * 0)
			r16 = fma(1, r28, 1.3400000333786011)
			r34 = fma(1, r28, 1.3400000333786011)
			r35 = fma(1, r28, 1.3400000333786011)
			r28 = (0.0 - r33)
			r33 = (r28 + r14)
			r14 = fma(r32, 2.0, 0)
			r32 = fma(r29, 2.0, 0)
			r29 = fma(r10, 2.0, 0)
			r10 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r3 >= 0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r17 * 0)
			r17 = (r3 >= 0.070000000298023224)
			r39 = (r17 and 1.0 or 0.0)
			r17 = fma(r38, (-1), 1)
			r40 = fma(r38, (-1), 1)
			r41 = fma(r38, (-1), 1)
			r42 = (0.0 - r39)
			r43 = fma(r38, r42, r38)
			r42 = (r3 >= 0.15999999642372131)
			r38 = (r42 and 1.0 or 0.0)
			r42 = fma(r27, r43, r17)
			r17 = (0.0 - r38)
			r27 = fma(r39, r17, r39)
			r39 = fma(r30, r43, r40)
			r40 = (r3 >= 0.28999999165534973)
			r30 = (r40 and 1.0 or 0.0)
			r40 = fma(r31, r43, r41)
			r41 = (r33 * 0)
			r33 = (r12 * 0)
			r12 = (r14 * r37)
			r43 = fma(r6, r27, r39)
			r39 = (0.0 - r30)
			r6 = fma(r38, r39, r38)
			r39 = (r37 * r10)
			r37 = (r3 >= 0.64999997615814209)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r15, r27, r40)
			r40 = fma(r13, r27, r42)
			r13 = fma(r34, r6, r43)
			r43 = (r32 * r41)
			r34 = fma(r39, (-2.0), r10)
			r10 = (0.0 - r38)
			r39 = fma(r30, r10, r30)
			r30 = fma(r35, r6, r37)
			r35 = (r3 >= 0.80000001192092896)
			r37 = (r35 and 1.0 or 0.0)
			r35 = (r29 * r33)
			r10 = fma(r16, r6, r40)
			r40 = (r33 * r36)
			r33 = fma(r12, (-2.0), r14)
			r12 = fma(r43, (-2.0), r32)
			r43 = fma(r19, r39, r13)
			r13 = (0.0 - r37)
			r19 = fma(r38, r13, r38)
			r38 = (r3 >= 0.9100000262260437)
			r13 = (r38 and 1.0 or 0.0)
			r38 = (r41 * r28)
			r41 = fma(r40, (-2.0), r36)
			r36 = fma(r18, r39, r10)
			r18 = A.ScaleAttr[2]
			r10 = (r2 + (-0.5))
			r2 = fma(r7, r39, r30)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r23, r19, r43)
			r23 = (0.0 - r13)
			r43 = fma(r37, r23, r37)
			r23 = fma(r38, (-2.0), r28)
			r28 = (r4 + (-0.5))
			r4 = fma(r10, 0, r41)
			r41 = fma(r5, r19, r36)
			r5 = fma(r24, r19, r2)
			r2 = fma(r25, r43, r7)
			r25 = (0.0 - r3)
			r7 = fma(r13, r25, r13)
			r25 = fma(r28, 0, r34)
			r34 = fma(r9, r43, r41)
			r9 = fma(r26, r43, r5)
			r26 = A.ScaleAttr[4]
			r43 = (r11 + (-0.5))
			r11 = fma(r21, r7, r2)
			r21 = fma(r33, r1, r25)
			r25 = A.ScaleAttr[3]
			r33 = fma(r20, r7, r34)
			r34 = fma(r22, r7, r9)
			r7 = fma(r43, 0, r23)
			r43 = fma(r3, 2.1700000762939453, r11)
			r11 = fma(r35, (-2.0), r29)
			r29 = (r1 + D[2][4])
			r35 = fma(r3, 2.1700000762939453, r33)
			r33 = fma(r3, 2.1700000762939453, r34)
			r34 = fma(r12, r1, r7)
			r7 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r23 = (r43 * r18)
			r18 = A.LocalPosAttr[1]
			r43 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r22 = fma(r11, r1, r4)
			r11 = (r8 * r35)
			r35 = cos(r21)
			r8 = sin(r21)
			r21 = sin(r22)
			K[18] = (r23 * D[3][3])
			r23 = cos(r22)
			r22 = cos(r34)
			r4 = (r33 * r25)
			r33 = sin(r34)
			K[26] = (r11 * D[3][2])
			r11 = ((-0.074000599547213899) * r29)
			r34 = exp2(r11)
			r11 = fma((-19.495720694526682), r34, 19.495720694526682)
			r34 = (0.0 - r11)
			r11 = (r34 + r29)
			r34 = (r11 * 19.999995231629555)
			r11 = (r34 * 0)
			r34 = (r11 * 0)
			r25 = (r11 * (-1))
			r1 = (r11 * 0)
			r11 = ((-0.074000599547213899) * r29)
			r29 = exp2(r11)
			r11 = fma(r29, (-19.999995231629555), 19.999995231629555)
			r29 = fma(r11, r7, r34)
			K[10] = (r4 * D[3][4])
			K[9] = (r23 * r22)
			K[12] = (0.0 - r21)
			r4 = (r35 * r22)
			r7 = (r8 * r33)
			K[14] = (r23 * r35)
			r34 = (r35 * r33)
			r35 = (r8 * r22)
			K[15] = fma(r21, r4, r7)
			K[17] = (r23 * r33)
			K[19] = (r23 * r8)
			r23 = fma(r11, r12, r25)
			r12 = fma(r11, r3, r1)
			r3 = (0.0 - r35)
			K[21] = fma(r21, r34, r3)
			r3 = fma(r29, r26, r18)
			r29 = (0.0 - r34)
			K[24] = fma(r21, r35, r29)
			r35 = fma(r12, r26, r9)
			K[28] = fma(r21, r7, r4)
			r21 = fma(r23, r26, r43)
			r43 = (r3 * D[4][1])
			r26 = (r3 * D[6][1])
			r23 = (r3 * D[5][1])
			r3 = fma(r21, D[4][2], r43)
			r43 = fma(r21, D[5][2], r23)
			r23 = fma(r35, D[4][3], r3)
			r3 = fma(r21, D[6][2], r26)
			r26 = fma(r35, D[5][3], r43)
			K[30] = (r23 + D[4][4])
			r23 = fma(r35, D[6][3], r3)
			K[22] = (r26 + D[5][4])
			K[16] = (r23 + D[6][4])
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r8)
			r8 = (K[26] * r6)
			r6 = (r5 * K[12])
			r9 = (K[10] * r7)
			r7 = fma(r8, K[9], r6)
			r6 = (r5 * K[14])
			r10 = fma(r8, K[15], r6)
			r6 = fma(r9, K[17], r7)
			r7 = (r5 * K[19])
			r11 = fma(K[21], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[24], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[28], r9, r5)
			r5 = (r10 * K[8])
			r8 = fma(r7, K[23], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = (r10 * K[27])
			r10 = fma(r7, K[7], r5)
			r5 = fma(r9, K[20], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r7, K[11], r6)
			r6 = fma(r9, K[13], r10)
			r10 = fma(K[30], r8, r5)
			r5 = fma(r9, K[25], r11)
			r9 = fma(K[22], r8, r6)
			r6 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r7 = fma(K[16], r8, r5)
			r5 = (r10 * W[2][1])
			r8 = (r10 * W[8][1])
			r12 = fma(r9, W[0][2], r6)
			r6 = fma(r9, W[1][2], r11)
			r11 = fma(r9, W[2][2], r5)
			r5 = (r10 * W[3][1])
			r13 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r6)
			r6 = fma(r7, W[2][3], r11)
			r11 = fma(r9, W[3][2], r5)
			r5 = (r10 * W[11][1])
			r14 = (r13 + W[0][4])
			r13 = (r12 + W[1][4])
			r12 = (r6 + W[2][4])
			r6 = fma(r7, W[3][3], r11)
			r11 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r12 + 0)
			r12 = (r6 + W[3][4])
			r6 = fma(r13, W[7][2], r11)
			r11 = fma(r13, W[6][2], r15)
			r15 = (r10 * W[9][1])
			r10 = fma(r14, W[7][3], r6)
			r6 = fma(r14, W[6][3], r11)
			r11 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[9][2], r15)
			r15 = fma(r9, W[8][2], r8)
			r9 = fma(r12, W[7][4], r10)
			r10 = fma(r12, W[6][4], r6)
			r6 = (1.0 / r9)
			r9 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[8][3], r15)
			r15 = (r9 + W[11][4])
			r9 = (r11 + W[9][4])
			r11 = (r5 + W[8][4])
			r5 = (r10 * r6)
			r6 = (r5 * r15)
			r3 = r11
			r2 = r9
			r1 = r6
			r4 = r15
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

