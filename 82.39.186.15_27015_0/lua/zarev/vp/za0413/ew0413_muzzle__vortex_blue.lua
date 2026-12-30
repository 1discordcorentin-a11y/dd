-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_muzzle__vortex_blue.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[11] = r4
			if (not r8) then
				r5 = 0
			end
			K[25] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[28] = r2
			else
				K[28] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[20] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[11] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[25] = r11
			end
			if (not r8) then
				K[20] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = (r6 * 2.0)
			r5 = floor(r11)
			r11 = A.RandomAttr[3]
			r4 = (r8 * 2.0)
			r10 = floor(r4)
			r4 = (r5 < 0.0)
			r12 = (r4 and 1.0 or 0.0)
			r4 = (r11 * 2.0)
			r9 = (r5 > 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = floor(r4)
			r4 = (r3 + 0)
			r2 = (0.0 - r12)
			r12 = (r2 + r5)
			r5 = (r3 + (-0.23000000417232513))
			r2 = (r3 + (-0.5899999737739563))
			r13 = fma(r4, 3.7480866747405042, 0.46182000637054443)
			r14 = (r10 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r4, 3.7480866747405042, 0.46182000637054443)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = fma(2.3732227104146584, r5, 1.3238799571990967)
			r17 = fma(0.78478028929766686, r2, 2.1782400608062744)
			r18 = fma(r4, 3.7480866747405042, 0.46182000637054443)
			r4 = fma(2.3732227104146584, r5, 1.3238799571990967)
			r19 = fma(2.3732227104146584, r5, 1.3238799571990967)
			r5 = (r9 < 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r15)
			r15 = (r5 + r10)
			r5 = (r9 > 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = fma(0.78478028929766686, r2, 2.1782400608062744)
			r10 = (r8 + r11)
			r21 = (r6 + r11)
			r22 = (0.0 - r20)
			r20 = (r22 + r9)
			r9 = (r1 * (-0.036525840746621956))
			r22 = (r6 + r8)
			r23 = fma(r10, 0.5, (-0.5))
			r10 = fma(r21, 0.5, (-0.5))
			r21 = (r3 >= 0)
			r24 = (r21 and 1.0 or 0.0)
			r21 = (r23 * 0)
			r23 = exp2(r9)
			r9 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r3 >= 0.23000000417232513)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r22, 0.5, (-0.5))
			r22 = fma(r24, (-0.46182000637054443), 0.46182000637054443)
			r29 = fma(r24, (-0.46182000637054443), 0.46182000637054443)
			r30 = fma(r24, (-0.46182000637054443), 0.46182000637054443)
			r31 = fma(0.78478028929766686, r2, 2.1782400608062744)
			r2 = (r3 >= 0.5899999737739563)
			r32 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r28)
			r33 = fma(r24, r2, r24)
			r24 = (r27 * 0)
			r27 = (r15 * 0)
			r15 = (0.0 - r32)
			r2 = fma(r28, r15, r28)
			r28 = fma(r13, r33, r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, r33, r29)
			r14 = fma(r24, 2.0, 0)
			r24 = fma(r18, r33, r30)
			r18 = fma(r21, 2.0, (-0.0087266461923718452))
			r21 = fma(r4, r2, r28)
			r28 = (0.0 - r3)
			r4 = fma(r32, r28, r32)
			r32 = fma(r16, r2, r22)
			r22 = (r20 * 0)
			r20 = (r14 * r27)
			r16 = (r12 * 0)
			r12 = fma(r19, r2, r24)
			r19 = fma(r31, r4, r21)
			r31 = fma(r5, r4, r32)
			r32 = (r18 * r22)
			r5 = (r27 * r10)
			r27 = fma(r20, (-2.0), r14)
			r20 = A.ScaleAttr[2]
			r14 = (r16 * r26)
			r21 = (r22 * r25)
			r22 = fma(r9, 2.0, 0)
			r9 = fma(r17, r4, r12)
			r4 = A.ScaleAttr[3]
			r17 = fma(r32, (-2.0), r18)
			r32 = fma(r5, (-2.0), r10)
			r5 = fma(r14, (-2.0), r26)
			r26 = (r6 + (-0.5))
			r6 = fma(r21, (-2.0), r25)
			r25 = (r22 * r16)
			r16 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = fma(r23, (-40.000038147009036), 40.000038147009036)
			r23 = fma(r26, 6.2831854820251465, r32)
			r26 = fma(r25, (-2.0), r22)
			r25 = fma(r16, 6.2831854820251465, r5)
			r5 = A.ScaleAttr[4]
			r16 = fma(r11, 6.2831854820251465, r6)
			r6 = fma(r3, 2.5, r31)
			r31 = (r1 + D[2][4])
			r1 = fma(r3, 2.5, r9)
			r9 = fma(r3, 2.5, r19)
			r19 = fma(r26, r8, r25)
			r26 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r11 = fma(r27, r8, r23)
			r27 = fma(r17, r8, r16)
			r17 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r23 = (r6 * r20)
			r20 = (r7 * r9)
			r9 = sin(r19)
			r7 = cos(r19)
			r19 = cos(r11)
			r6 = sin(r11)
			K[16] = (r23 * D[3][3])
			r23 = cos(r27)
			r11 = sin(r27)
			r27 = (r1 * r4)
			K[21] = (r20 * D[3][2])
			r20 = ((-0.15200313166341733) * r31)
			r4 = exp2(r20)
			r20 = fma((-9.4912190572137671), r4, 9.4912190572137671)
			r4 = (0.0 - r20)
			r20 = (r4 + r31)
			r4 = (r20 * 9.9999976158147774)
			r20 = (r4 * 0)
			r4 = (r20 * 0)
			r1 = (r20 * (-1))
			r22 = (r20 * 0)
			r20 = ((-0.15200313166341733) * r31)
			r31 = exp2(r20)
			r20 = fma(r31, (-9.9999976158147774), 9.9999976158147774)
			r31 = fma(r20, r26, r4)
			K[13] = (r7 * r19)
			r4 = (r19 * r23)
			r26 = (r6 * r11)
			K[9] = (r27 * D[3][4])
			K[10] = (0.0 - r9)
			K[17] = (r7 * r23)
			r27 = fma(r20, r25, r1)
			r1 = (r19 * r11)
			K[14] = fma(r9, r4, r26)
			r19 = (r6 * r23)
			K[15] = (r7 * r11)
			K[22] = (r7 * r6)
			r6 = fma(r20, r3, r22)
			r3 = (0.0 - r19)
			K[18] = fma(r9, r1, r3)
			r3 = fma(r31, r5, r17)
			r31 = (0.0 - r1)
			K[30] = fma(r9, r19, r31)
			K[8] = fma(r9, r26, r4)
			r4 = fma(r27, r5, r16)
			r16 = (r3 * D[4][1])
			r27 = (r3 * D[6][1])
			r9 = (r3 * D[5][1])
			r3 = fma(r6, r5, r8)
			r8 = fma(r4, D[4][2], r16)
			r16 = fma(r4, D[5][2], r9)
			r9 = fma(r3, D[4][3], r8)
			r8 = fma(r4, D[6][2], r27)
			r4 = fma(r3, D[5][3], r16)
			K[24] = (r9 + D[4][4])
			r9 = fma(r3, D[6][3], r8)
			K[26] = (r4 + D[5][4])
			K[19] = (r9 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.05000000074505806), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[10])
			r9 = (r5 * K[13])
			r10 = (K[9] * r7)
			r7 = fma(r8, K[17], r6)
			r6 = fma(r8, K[14], r9)
			r9 = fma(K[15], r10, r7)
			r7 = (r5 * K[22])
			r11 = fma(K[18], r10, r6)
			r6 = (0.0 * r5)
			r5 = (0.0 + r9)
			r9 = fma(r8, K[30], r7)
			r7 = fma(0.0, r8, r6)
			r6 = (0.0 + r11)
			r11 = (r5 * K[29])
			r8 = fma(K[8], r10, r9)
			r9 = (r5 * K[28])
			r12 = fma(0.0, r10, r7)
			r10 = fma(r6, K[23], r11)
			r11 = (0.0 + r8)
			r8 = (r5 * K[27])
			r5 = fma(r6, K[7], r9)
			r9 = fma(r11, K[20], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r6, K[11], r8)
			r8 = fma(r11, K[12], r5)
			r5 = fma(K[24], r10, r9)
			r9 = fma(r11, K[25], r12)
			r11 = fma(K[26], r10, r8)
			r8 = (r5 * W[0][1])
			r12 = (r5 * W[2][1])
			r6 = fma(K[19], r10, r9)
			r10 = (r5 * W[1][1])
			r9 = (r5 * W[9][1])
			r7 = fma(r11, W[0][2], r8)
			r8 = fma(r11, W[2][2], r12)
			r12 = fma(r11, W[1][2], r10)
			r10 = (r5 * W[3][1])
			r13 = fma(r11, W[9][2], r9)
			r9 = fma(r6, W[0][3], r7)
			r7 = fma(r6, W[2][3], r8)
			r8 = fma(r6, W[1][3], r12)
			r12 = fma(r11, W[3][2], r10)
			r10 = fma(r6, W[9][3], r13)
			r13 = (r9 + W[0][4])
			r9 = (r7 + W[2][4])
			r7 = (r8 + W[1][4])
			r8 = fma(r6, W[3][3], r12)
			r12 = (r10 + W[9][4])
			r10 = (r13 * W[7][1])
			r14 = (r9 + 0.10000000149011612)
			r9 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = fma(r7, W[7][2], r10)
			r10 = fma(r7, W[6][2], r9)
			r7 = (r5 * W[8][1])
			r9 = fma(r14, W[7][3], r8)
			r8 = (r5 * W[11][1])
			r5 = fma(r14, W[6][3], r10)
			r10 = fma(r11, W[8][2], r7)
			r7 = fma(r13, W[7][4], r9)
			r9 = fma(r11, W[11][2], r8)
			r8 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r5)
			r13 = fma(r6, W[8][3], r10)
			r10 = fma(r6, W[11][3], r9)
			r9 = (r13 + W[8][4])
			r13 = (r10 + W[11][4])
			r10 = (r7 * r8)
			r8 = (r10 * r13)
			r4 = r9
			r3 = r12
			r1 = r8
			r2 = r13
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

