-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_impact__vortex_orange_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = sqrt(r5)
			r9 = mn(0.0, r4)
			r10 = sqrt(r7)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			r12 = (r8 > 0.0)
			r13 = (r9 + r2)
			r9 = (r10 > 0.0)
			r2 = (r6 > 0.0)
			r14 = r8
			r8 = r10
			r10 = r7
			r15 = r5
			r16 = r6
			if r12 then
				r6 = rsq(r5)
				r5 = r6
			else
				r5 = 0
			end
			r6 = r5
			if (not r12) then
				r6 = 0
			end
			K[28] = r6
			if r9 then
				r5 = rsq(r7)
				r14 = r5
			end
			r5 = r14
			if (not r9) then
				r5 = 0
			end
			K[9] = r5
			if r2 then
				r14 = rsq(r11)
				r8 = r14
			end
			if r12 then
				r14 = (r6 * D[8][1])
				K[21] = r14
			else
				K[21] = 0
			end
			if r12 then
				r14 = (r6 * D[9][1])
				K[10] = r14
			else
				K[10] = 0
			end
			if r9 then
				r14 = (r5 * D[8][2])
				r11 = r14
			else
				r11 = 0
			end
			K[11] = r11
			if r9 then
				r11 = (r5 * D[9][2])
				r14 = r11
			else
				r14 = 0
			end
			K[26] = r14
			if r12 then
				r12 = (r6 * D[10][1])
				K[28] = r12
			end
			if r9 then
				r12 = (r5 * D[10][2])
				K[9] = r12
			end
			if (not r9) then
				K[26] = 0
			end
			if (not r9) then
				K[11] = 0
			end
			if (not r2) then
				r10 = 0
			end
			K[19] = r10
			if (not r2) then
				r15 = 0
			end
			K[7] = r15
			if (not r2) then
				r16 = 0
			end
			K[18] = r16
			if r2 then
				r16 = (r8 * D[8][3])
				K[18] = r16
			end
			if r2 then
				r16 = (r8 * D[9][3])
				K[7] = r16
			end
			if r2 then
				r2 = (r8 * D[10][3])
				K[19] = r2
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r16 = (r4 * 2.0)
			r15 = floor(r16)
			r16 = (r4 + r2)
			r10 = (r2 + r8)
			r9 = (r4 + r8)
			r12 = fma(r16, 0.5, (-0.5))
			r16 = fma(r10, 0.5, (-0.5))
			r10 = fma(r9, 0.5, (-0.5))
			r9 = (r3 + 0)
			r5 = (r3 + (-0.5899999737739563))
			r6 = (r15 < 0.0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = (r15 > 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = (r2 * 2.0)
			r11 = (0.0 - r14)
			r14 = (r11 + r15)
			r11 = floor(r6)
			r6 = (r8 * 2.0)
			r15 = floor(r6)
			r6 = (r3 >= 0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.23000000417232513))
			r17 = fma(0.78478028929766686, r5, 2.1782400608062744)
			r18 = fma(0.78478028929766686, r5, 2.1782400608062744)
			r19 = (r12 * 0)
			r12 = fma(0.78478028929766686, r5, 2.1782400608062744)
			r5 = (r1 * (-0.036525840746621956))
			r20 = fma(r9, 3.7480866747405042, 0.46182000637054443)
			r21 = fma(r9, 3.7480866747405042, 0.46182000637054443)
			r22 = fma(r9, 3.7480866747405042, 0.46182000637054443)
			r9 = (r15 < 0.0)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (r15 > 0.0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r24 = (r11 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r26 = (r11 > 0.0)
			r11 = (r26 and 1.0 or 0.0)
			r26 = fma(2.3732227104146584, r6, 1.3238799571990967)
			r6 = (0.0 - r23)
			r23 = (r6 + r15)
			r6 = fma(r7, (-0.46182000637054443), 0.46182000637054443)
			r15 = (r3 >= 0.23000000417232513)
			r27 = (r15 and 1.0 or 0.0)
			r15 = (r16 * 0)
			r16 = exp2(r5)
			r5 = (r10 * 0)
			r10 = fma(r19, 2.0, 0)
			r19 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r7, (-0.46182000637054443), 0.46182000637054443)
			r31 = fma(r7, (-0.46182000637054443), 0.46182000637054443)
			r32 = (0.0 - r25)
			r25 = (r32 + r11)
			r11 = (0.0 - r27)
			r32 = fma(r7, r11, r7)
			r7 = fma(r15, 2.0, 0.0052359877154231071)
			r15 = (r3 >= 0.5899999737739563)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r23 * 0)
			r23 = A.ScaleAttr[3]
			r33 = fma(r5, 2.0, 0)
			r5 = fma(r20, r32, r30)
			r30 = fma(r21, r32, r31)
			r31 = (0.0 - r11)
			r21 = fma(r27, r31, r27)
			r27 = fma(r22, r32, r6)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = (r25 * 0)
			r25 = fma(r16, (-40.000038147009036), 40.000038147009036)
			r16 = fma(r9, r21, r5)
			r5 = fma(r24, r21, r30)
			r30 = (0.0 - r3)
			r24 = fma(r11, r30, r11)
			r11 = (r14 * 0)
			r14 = A.ScaleAttr[2]
			r30 = fma(r26, r21, r27)
			r26 = (r4 + (-0.5))
			r4 = (r8 + (-0.5))
			r8 = fma(r17, r24, r16)
			r17 = (r10 * r6)
			r16 = (r7 * r15)
			r27 = (r6 * r19)
			r6 = fma(r18, r24, r5)
			r18 = A.ScaleAttr[4]
			r5 = fma(r12, r24, r30)
			r30 = (r11 * r29)
			r12 = fma(r17, (-2.0), r10)
			r17 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r21 = fma(r16, (-2.0), r7)
			r7 = fma(r27, (-2.0), r19)
			r27 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r9 = (r1 + D[2][4])
			r1 = (r33 * r11)
			r11 = fma(r30, (-2.0), r29)
			r30 = (r15 * r28)
			r15 = (r2 + (-0.5))
			r2 = fma(r26, 0.87266463041305542, r7)
			r26 = fma(r1, (-2.0), r33)
			r33 = fma(r4, 1.5707963705062866, r11)
			r4 = fma(r30, (-2.0), r28)
			r30 = fma(r3, 2.5, r6)
			r6 = fma(r12, r25, r2)
			r2 = fma(r3, 2.5, r8)
			r8 = fma(r3, 2.5, r5)
			r3 = fma(r26, r25, r33)
			r26 = fma(r15, 6.2831854820251465, r4)
			r4 = ((-0.15200313166341733) * r9)
			r15 = exp2(r4)
			r4 = fma((-9.4912190572137671), r15, 9.4912190572137671)
			r15 = (0.0 - r4)
			r4 = (r15 + r9)
			r15 = (r4 * 9.9999976158147774)
			r4 = (r15 * 0)
			r15 = (r4 * 0)
			r33 = (r4 * (-1))
			r5 = (r4 * 0)
			r4 = ((-0.15200313166341733) * r9)
			r9 = exp2(r4)
			r4 = fma(r9, (-9.9999976158147774), 9.9999976158147774)
			r9 = fma(r21, r25, r26)
			r25 = (r30 * r14)
			r30 = (r13 * r2)
			r13 = fma(r4, r17, r15)
			r15 = cos(r6)
			r17 = sin(r6)
			r6 = (r8 * r23)
			r23 = cos(r9)
			r8 = sin(r9)
			K[27] = (r25 * D[3][3])
			r25 = cos(r3)
			r9 = fma(r4, r10, r33)
			r10 = sin(r3)
			K[29] = (r30 * D[3][2])
			K[12] = (r6 * D[3][4])
			r6 = fma(r4, r24, r5)
			r4 = fma(r13, r18, r27)
			r13 = fma(r9, r18, r19)
			r9 = (r15 * r23)
			r19 = (r17 * r23)
			r27 = (r17 * r8)
			K[16] = (r25 * r15)
			K[13] = (r25 * r23)
			K[14] = (0.0 - r10)
			K[15] = (r25 * r17)
			r17 = (r15 * r8)
			K[22] = fma(r10, r9, r27)
			K[24] = (r25 * r8)
			r25 = (0.0 - r19)
			K[20] = fma(r10, r17, r25)
			r25 = (0.0 - r17)
			K[30] = fma(r10, r19, r25)
			K[8] = fma(r10, r27, r9)
			r10 = (r4 * D[4][1])
			r27 = (r4 * D[6][1])
			r9 = fma(r6, r18, r16)
			r6 = (r4 * D[5][1])
			r4 = fma(r13, D[4][2], r10)
			r10 = fma(r13, D[5][2], r6)
			r6 = fma(r9, D[4][3], r4)
			r4 = fma(r13, D[6][2], r27)
			r27 = fma(r9, D[5][3], r10)
			K[23] = (r6 + D[4][4])
			r6 = fma(r9, D[6][3], r4)
			K[25] = (r27 + D[5][4])
			K[17] = (r6 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.05000000074505806), r6)
			r6 = (K[27] * r5)
			r5 = (K[29] * r8)
			r8 = (K[12] * r7)
			r7 = (r6 * K[14])
			r9 = (r6 * K[16])
			r10 = fma(r5, K[13], r7)
			r7 = (r6 * K[15])
			r11 = fma(r5, K[22], r9)
			r9 = fma(K[24], r8, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[30], r7)
			r7 = fma(K[20], r8, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[8], r8, r6)
			r6 = (0.0 + r7)
			r7 = (r11 * K[21])
			r5 = (r11 * K[10])
			r12 = fma(0.0, r8, r9)
			r9 = (0.0 + r10)
			r10 = fma(r6, K[11], r7)
			r7 = fma(r6, K[26], r5)
			r5 = (r11 * K[28])
			r11 = fma(r9, K[18], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r6, K[9], r5)
			r6 = fma(r9, K[7], r7)
			r7 = fma(K[23], r10, r11)
			r11 = fma(r9, K[19], r12)
			r12 = fma(K[25], r10, r6)
			r6 = (r7 * W[0][1])
			r9 = (r7 * W[1][1])
			r5 = fma(K[17], r10, r11)
			r11 = (r7 * W[2][1])
			r10 = (r7 * W[9][1])
			r8 = fma(r12, W[0][2], r6)
			r6 = fma(r12, W[1][2], r9)
			r9 = (r7 * W[3][1])
			r13 = fma(r12, W[2][2], r11)
			r11 = fma(r12, W[9][2], r10)
			r10 = fma(r5, W[0][3], r8)
			r8 = fma(r5, W[1][3], r6)
			r6 = fma(r5, W[2][3], r13)
			r13 = fma(r5, W[9][3], r11)
			r11 = (r10 + W[0][4])
			r10 = (r8 + W[1][4])
			r8 = fma(r12, W[3][2], r9)
			r9 = (r6 + W[2][4])
			r6 = (r11 * W[7][1])
			r14 = (r11 * W[6][1])
			r11 = fma(r5, W[3][3], r8)
			r8 = (r9 + 0.10000000149011612)
			r9 = (r13 + W[9][4])
			r13 = fma(r10, W[7][2], r6)
			r6 = fma(r10, W[6][2], r14)
			r14 = (r11 + W[3][4])
			r11 = (r7 * W[11][1])
			r10 = (r7 * W[8][1])
			r7 = fma(r8, W[7][3], r13)
			r13 = fma(r8, W[6][3], r6)
			r6 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[8][2], r10)
			r12 = fma(r14, W[7][4], r7)
			r7 = fma(r14, W[6][4], r13)
			r14 = (1.0 / r12)
			r12 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[8][3], r11)
			r11 = (r12 + W[11][4])
			r12 = (r6 + W[8][4])
			r6 = (r7 * r14)
			r7 = (r6 * r11)
			r3 = r12
			r4 = r9
			r1 = r7
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

